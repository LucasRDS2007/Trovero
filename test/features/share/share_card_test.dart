import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_review.dart';
import 'package:trovero/features/journal/models/journal.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/features/share/views/widgets/share_card_frame.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';

import '../../open_item.dart';
import '../../signed_in_app.dart';

void main() {
  for (final (format, height) in [
    (ShareCardFormat.story, 1920),
    (ShareCardFormat.square, 1080),
  ]) {
    testWidgets('A imagem ${format.name} tem sempre o mesmo tamanho', (
      tester,
    ) async {
      // Uma tela pequena só encolhe a prévia.
      tester.view.physicalSize = const Size(200, 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final frame = GlobalKey<ShareCardFrameState>();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: ShareCardFrame(
            key: frame,
            format: format,
            child: const Text('Cartão'),
          ),
        ),
      );
      final size = await tester.runAsync(() async {
        final image = await decodeImageFromList(
          await frame.currentState!.toPng(),
        );
        return (image.width, image.height);
      });
      expect(size, (1080, height));
    });
  }

  test('As fotos do cartão vão das preferidas às que não agradaram', () async {
    final folder = Directory.systemTemp.createTempSync('trovero_card');
    addTearDown(() => folder.deleteSync(recursive: true));
    await ImageStorage.instance.load(folder: folder);
    Item done(String name, int? rating, {bool hasPhoto = true}) => Item.create(
      name: name,
      categoryId: 'livros',
      statusId: 'done',
      image: hasPhoto
          ? const ImageRef(source: ImageSource.gallery, fileName: 'a.jpg')
          : null,
    ).withReview(ItemReview(rating: rating, doneOn: DateTime(2026, 5, 2)));

    final journal = Journal([
      done('Sem reação', null),
      done('Gostei', 4),
      done('Ok', 3),
      done('Joia sem foto', 5, hasPhoto: false),
      done('Joia', 5),
    ], today: DateTime(2026, 12, 25));
    expect(journal.current.withPhoto.map((item) => item.name), [
      'Joia',
      'Gostei',
      'Sem reação',
      'Ok',
    ]);
  });

  group('Pelo menu', () {
    setUp(() => LocalStorage.instance.load(inMemory: true));
    tearDown(Hive.close);

    testWidgets('O comentário só aparece no cartão se a pessoa ligar', (
      tester,
    ) async {
      final trip = ItemCollection.create(name: 'Férias');
      await CollectionRepository().save(trip);
      await ItemRepository().save(
        Item.create(
          name: 'Praia',
          statusId: 'done',
          notes: 'Levar protetor',
          collectionIds: [trip.id],
        ).withReview(const ItemReview(rating: 5, comment: 'Voltaria sempre.')),
      );
      await tester.pumpWidget(signedInApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coleções'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Férias'));
      await tester.pumpAndSettle();
      await openItem(tester, 'Praia');
      await openMenu(tester);
      await tester.tap(find.text('Compartilhar'));
      await tester.pumpAndSettle();

      expect(find.text('Joia rara'), findsOneWidget);
      expect(find.textContaining('Voltaria'), findsNothing);
      await tester.tap(find.text('Mostrar comentário'));
      await tester.pumpAndSettle();
      expect(find.text('“Voltaria sempre.”'), findsOneWidget);
      expect(find.textContaining('protetor'), findsNothing);
    });

    testWidgets('O cartão da coleção diz quantos itens não couberam', (
      tester,
    ) async {
      final trip = ItemCollection.create(name: 'Férias');
      await CollectionRepository().save(trip);
      for (var i = 1; i <= 9; i++) {
        await ItemRepository().save(
          Item.create(name: 'Passeio $i', collectionIds: [trip.id]),
        );
      }
      await tester.pumpWidget(signedInApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coleções'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Férias'));
      await tester.pumpAndSettle();
      await openMenu(tester);
      await tester.tap(find.text('Compartilhar'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Passeio'), findsNWidgets(7));
      expect(find.text('e mais 2'), findsOneWidget);
      await tester.tap(find.text('Quadrado'));
      await tester.pumpAndSettle();
      expect(find.text('e mais 6'), findsOneWidget);
    });
  });
}

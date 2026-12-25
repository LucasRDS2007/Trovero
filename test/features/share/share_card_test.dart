import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_review.dart';
import 'package:trovero/features/journal/models/journal.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/features/share/views/widgets/share_card_frame.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/storage/image_storage.dart';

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
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/views/widgets/item_taps.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_flight.dart';
import 'package:trovero/shared/widgets/app_header.dart';

import '../open_item.dart';
import '../signed_in_app.dart';

void main() {
  setUp(() async {
    await LocalStorage.instance.load(inMemory: true);
    for (final name in ['Filmes', 'Livros']) {
      final category = Category.create(
        name: name,
        iconKey: 'book',
        colorKey: 'blue',
      );
      await CategoryRepository().save(category);
      await ItemRepository().save(
        Item.create(
          name: 'Item de $name',
          categoryId: category.id,
          statusId: 'wishlist',
        ),
      );
    }
  });
  tearDown(Hive.close);

  final flight = find.byType(AppBandFlight);
  const frame = Duration(milliseconds: 16);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
  }

  Finder bandOf(String text) =>
      find.ancestor(of: find.text(text), matching: find.byType(AppBand));

  Future<void> start(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(frame);
  }

  testWidgets('A faixa cresce até virar o topo, e volta ao lugar dela', (
    tester,
  ) async {
    await open(tester);
    final place = tester.getRect(bandOf('Filmes'));

    await tester.tap(find.text('Filmes'));
    await start(tester);
    expect(flight, findsOne);
    expect(tester.getRect(flight).top, closeTo(place.top, 8));
    await tester.pump(const Duration(milliseconds: 140));
    expect(tester.getRect(flight).top, lessThan(place.top));
    expect(tester.getRect(flight).height, greaterThan(place.height));
    await tester.pumpAndSettle();
    expect(flight, findsNothing);
    final header = tester.getRect(find.byType(AppHeader));

    await tester.tap(find.byTooltip('Voltar'));
    await start(tester);
    expect(flight, findsOne);
    expect(tester.getRect(flight).height, closeTo(header.height, 8));
    await tester.pumpAndSettle();
    expect(flight, findsNothing);
    expect(tester.getRect(bandOf('Filmes')), place);
  });

  testWidgets('A foto começa e termina no enquadramento de cada lado', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('trovero_hero');
    addTearDown(() => folder.deleteSync(recursive: true));
    await tester.runAsync(() => ImageStorage.instance.load(folder: folder));
    ImageStorage.instance.fileOf('capa.jpg').writeAsBytesSync([0]);
    await CollectionRepository().save(
      ItemCollection.create(name: 'Férias').withCover(
        const ImageRef(
          source: ImageSource.gallery,
          fileName: 'capa.jpg',
          crop: PhotoCrop(
            left: .1,
            top: .2,
            width: .6,
            height: .4,
            imageRatio: .8,
          ),
        ),
      ),
    );
    await open(tester);
    await tester.tap(find.text('Coleções').last);
    await tester.pumpAndSettle();

    Rect photoIn(Finder parent) => tester.getRect(
      find.descendant(of: parent, matching: find.byType(Image)).last,
    );
    void expectClose(Rect a, Rect b) {
      expect((a.topLeft - b.topLeft).distance, lessThan(3));
      expect((a.bottomRight - b.bottomRight).distance, lessThan(3));
    }

    final inBand = photoIn(bandOf('Férias'));
    await tester.tap(find.text('Férias'));
    await start(tester);
    await tester.pump(const Duration(milliseconds: 275));
    final landing = photoIn(flight);
    await tester.pumpAndSettle();
    expectClose(landing, photoIn(find.byType(AppHeader)));

    await tester.tap(find.byTooltip('Voltar'));
    await start(tester);
    await tester.pump(const Duration(milliseconds: 275));
    expectClose(photoIn(flight), inBand);
    await tester.pumpAndSettle();
  });

  testWidgets('Voltar no meio do caminho não deixa nada para trás', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Livros'));
    await start(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(flight, findsNothing);
    expect(find.text('Livros').hitTestable(), findsOne);

    await tester.tap(find.text('Livros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Item de Livros'));
    await tester.pump(ItemTaps.doubleTapWindow);
    await start(tester);
    expect(flight, findsOne);
    await tester.pumpAndSettle();
    expect(find.text('Item de Livros').hitTestable(), findsOne);
  });

  testWidgets('Pela barra de baixo ou ao excluir, a tela só fecha', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Livros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Item de Livros'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coleções').hitTestable());
    await start(tester);
    expect(flight, findsNothing);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Categorias').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Livros'));
    await start(tester);
    expect(flight, findsOne);
    await tester.pumpAndSettle();
    await openMenu(tester);
    await tester.tap(find.text('Excluir categoria'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Excluir').last);
    await start(tester);
    expect(flight, findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Livros'), findsNothing);
    expect(find.text('Filmes'), findsOne);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/items/controllers/item_draw_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_draw_page.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_draw_reel.dart';
import 'package:trovero/shared/storage/local_storage.dart';

import '../../signed_in_app.dart';

void main() {
  late Category books;

  setUp(() async {
    await LocalStorage.instance.load(inMemory: true);
    books = Category.create(
      name: 'Livros',
      iconKey: 'book',
      colorKey: 'blue',
      statusNames: ['', 'Lendo', ''],
    );
    await CategoryRepository().save(books);
  });
  tearDown(Hive.close);

  Item book(String name, [ItemStatus status = ItemStatus.onList]) =>
      Item.create(name: name, categoryId: books.id).withStatus(status);

  Future<void> open(
    WidgetTester tester,
    List<Item> items, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final item in items) {
      await ItemRepository().save(item);
    }
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
  }

  ItemDrawReel reel(WidgetTester tester) =>
      tester.widget(find.byType(ItemDrawReel));
  Item winner(WidgetTester tester) =>
      reel(tester).items[reel(tester).winnerIndex];

  test('Sorteia só o que está na lista, sem repetir até passar por todos', () {
    final items = [
      for (final name in ['A', 'B', 'C', 'D']) book(name),
      book('Lendo', ItemStatus.enjoying),
      book('Lido', ItemStatus.done),
    ];
    final draw = ItemDrawController(items);
    Item? last;
    for (var round = 0; round < 20; round++) {
      final names = <String>{};
      for (var i = 0; i < 4; i++) {
        expect(draw.winner, isNot(last));
        last = draw.winner;
        names.add(draw.winner.name);
        draw.draw();
      }
      expect(names, {'A', 'B', 'C', 'D'});
    }
  });

  test('A volta continua de onde parou e não mostra dois iguais seguidos', () {
    for (final count in [2, 3, 7]) {
      final draw = ItemDrawController([
        for (var i = 0; i < count; i++) book('$i'),
      ]);
      for (var i = 0; i < 30; i++) {
        final previous = draw.winner;
        draw.draw();
        expect(draw.reel[ItemDrawController.margin], previous);
        expect(draw.reel[draw.winnerIndex], draw.winner);
        for (var j = 1; j < draw.reel.length; j++) {
          expect(draw.reel[j], isNot(draw.reel[j - 1]));
        }
      }
    }
  });

  testWidgets('Só aparece com dois itens na lista', (tester) async {
    await open(tester, [book('Duna'), book('Emma', ItemStatus.done)]);
    expect(find.byTooltip('Sortear'), findsNothing);
    await ItemRepository().save(book('Ubik'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Sortear'), findsOneWidget);
  });

  testWidgets('Sorteia, muda o status e deixa desfazer', (tester) async {
    await open(tester, [book('Duna'), book('Ubik'), book('Emma')]);
    await tester.tap(find.text('Livros'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sortear'));
    await tester.pumpAndSettle();

    final first = winner(tester);
    await tester.tap(find.text('Sortear outro'));
    await tester.pumpAndSettle();
    final second = winner(tester);
    expect(second.name, isNot(first.name));

    ItemStatus status() =>
        ItemRepository().getAll().firstWhere((i) => i.id == second.id).status;
    await tester.tap(find.text('Marcar como Lendo'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemDrawPage), findsNothing);
    expect(status(), ItemStatus.enjoying);
    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(status(), ItemStatus.onList);
  });

  testWidgets('O botão Pular mostra logo o resultado e dá lugar aos outros', (
    tester,
  ) async {
    await open(tester, [book('Duna'), book('Ubik')]);
    await tester.tap(find.byTooltip('Sortear'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Sortear outro').hitTestable(), findsNothing);
    await tester.tap(find.text('Pular'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Sortear outro').hitTestable(), findsOneWidget);
    expect(find.text('Pular').hitTestable(), findsNothing);

    // O próximo sorteio também pode ser pulado.
    await tester.tap(find.text('Sortear outro'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Pular').hitTestable(), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('Com as animações desligadas, o resultado aparece direto', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await open(tester, [book('Duna'), book('Ubik')]);
    await tester.tap(find.byTooltip('Sortear'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Sortear outro').hitTestable(), findsOneWidget);
    final first = winner(tester);
    await tester.tap(find.text('Sortear outro'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(winner(tester), isNot(first));
    expect(find.text('Sortear outro').hitTestable(), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('Um toque pula para o fim, e tocar no sorteado abre o item', (
    tester,
  ) async {
    await open(tester, [book('Duna'), book('Ubik')]);
    await tester.tap(find.byTooltip('Sortear'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(ItemDrawReel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    // Sem o toque, ainda estaria girando.
    expect(find.text('Sortear outro').hitTestable(), findsOneWidget);

    final name = winner(tester).name;
    await tester.tapAt(tester.getCenter(find.byType(ItemDrawReel)));
    await tester.pumpAndSettle();
    expect(tester.widget<ItemPage>(find.byType(ItemPage)).item.name, name);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemDrawPage), findsNothing);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 640), 1.6),
    (const Size(900, 1200), 1.0),
  ]) {
    testWidgets('Cabe em ${size.width} com fonte $scale', (tester) async {
      await open(
        tester,
        [
          book('Um nome de livro muito comprido que não acaba'),
          book('Outro nome de livro também bastante comprido'),
        ],
        size: size,
        textScale: scale,
      );
      await tester.tap(find.byTooltip('Sortear'));
      await tester.pumpAndSettle();
      expect(find.text('Sortear outro').hitTestable(), findsOneWidget);
    });
  }
}

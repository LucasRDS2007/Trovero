import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_status_button.dart';
import 'package:trovero/features/items/views/widgets/item_status_wheel.dart';
import 'package:trovero/shared/storage/local_storage.dart';

import '../../signed_in_app.dart';

void main() {
  const names = ['Quero ler', 'Lendo', 'Lido'];
  const hint = 'Dica: segure o item na lista para mudar mais rápido.';

  setUp(() async {
    await LocalStorage.instance.load(inMemory: true);
    final category = Category.create(
      name: 'Livros',
      iconKey: 'book',
      colorKey: 'blue',
      statusNames: names,
    );
    await CategoryRepository().save(category);
    for (final name in ['Duna', 'Emma', 'Ubik']) {
      await ItemRepository().save(
        Item.create(name: name, categoryId: category.id, statusId: 'onList'),
      );
    }
  });
  tearDown(Hive.close);

  final wheel = find.byType(ItemStatusWheel);
  ItemStatus statusOf(String name) =>
      ItemRepository().getAll().firstWhere((item) => item.name == name).status;

  Future<void> openCategory(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Livros'));
    await tester.pumpAndSettle();
  }

  /// Segura o item até a meia-lua abrir.
  Future<TestGesture> hold(WidgetTester tester, String name) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.text(name)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(wheel, findsOneWidget);
    return gesture;
  }

  /// Fecha o painel "Como foi?", se ele abriu.
  Future<void> closeReview(WidgetTester tester) async {
    if (find.text('Como foi?').evaluate().isEmpty) return;
    await tester.tapAt(const Offset(200, 10));
    await tester.pumpAndSettle();
  }

  /// Uma pedra da meia-lua.
  Finder stone(String name) => find.descendant(
    of: wheel,
    matching: find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == name,
    ),
  );

  Finder button(String name) => find.descendant(
    of: find.ancestor(of: find.text(name), matching: find.byType(Row)).first,
    matching: find.byType(ItemStatusButton),
  );

  testWidgets('Segurar, arrastar e soltar muda o status e a ordem', (
    tester,
  ) async {
    await openCategory(tester);
    final last = tester.getTopLeft(find.text('Duna')).dy;
    final gesture = await hold(tester, 'Duna');

    await gesture.moveTo(tester.getCenter(stone('Lendo')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: wheel, matching: find.text('Lendo')),
      findsOneWidget,
    );
    await gesture.up();

    // No meio do caminho, a faixa já saiu do lugar, mas não chegou.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    final middle = tester.getTopLeft(find.text('Duna')).dy;
    await tester.pumpAndSettle();
    final first = tester.getTopLeft(find.text('Duna')).dy;

    expect(statusOf('Duna'), ItemStatus.enjoying);
    expect(wheel, findsNothing);
    expect(first, lessThan(middle));
    expect(middle, lessThan(last));
    expect(find.byType(ItemPage), findsNothing);
  });

  testWidgets('Soltar longe das pedras não muda nada', (tester) async {
    await openCategory(tester);
    final gesture = await hold(tester, 'Duna');
    await gesture.moveBy(const Offset(0, 90));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(wheel, findsNothing);
    expect(statusOf('Duna'), ItemStatus.onList);
  });

  testWidgets('Soltar sem arrastar deixa aberta para tocar', (tester) async {
    await openCategory(tester);
    final gesture = await hold(tester, 'Duna');
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.descendant(of: wheel, matching: find.text('Lido')), findsOne);

    await tester.tap(stone('Lido'));
    await tester.pumpAndSettle();
    expect(wheel, findsNothing);
    expect(statusOf('Duna'), ItemStatus.done);
  });

  testWidgets('Tocar na pedra abre; fora ou voltar fecha', (tester) async {
    await openCategory(tester);
    await tester.tap(button('Emma'));
    await tester.pumpAndSettle();
    expect(wheel, findsOneWidget);
    await tester.tapAt(const Offset(20, 820));
    await tester.pumpAndSettle();
    expect(wheel, findsNothing);

    await tester.tap(button('Emma'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(wheel, findsNothing);
    // Continua na categoria.
    expect(find.text('Emma'), findsOneWidget);
    expect(find.text('Novo item'), findsOneWidget);
    expect(statusOf('Emma'), ItemStatus.onList);
  });

  testWidgets('Fechar a lista com a meia-lua aberta não dá erro', (
    tester,
  ) async {
    await openCategory(tester);
    await tester.tap(button('Emma'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('Funciona na busca', (tester) async {
    await openCategory(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Buscar em tudo'));
    await tester.pumpAndSettle();
    await tester.tap(button('Ubik'));
    await tester.pumpAndSettle();
    await tester.tap(stone('Lendo'));
    await tester.pumpAndSettle();

    expect(statusOf('Ubik'), ItemStatus.enjoying);
    expect(find.text('Livros · Lendo'), findsOneWidget);
  });

  testWidgets('A dica aparece uma vez, na terceira mudança pelo item', (
    tester,
  ) async {
    await openCategory(tester);
    await tester.tap(find.text('Duna'));
    await tester.pumpAndSettle();

    for (final name in ['Lendo', 'Lido']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      await closeReview(tester);
      expect(find.text(hint), findsNothing);
    }
    await tester.tap(find.text('Lendo'));
    await tester.pumpAndSettle();
    expect(find.text(hint), findsOneWidget);

    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lido'));
    await tester.pumpAndSettle();
    await closeReview(tester);
    expect(find.text(hint), findsNothing);
  });

  testWidgets('Quem já usou a pedra não vê a dica', (tester) async {
    await openCategory(tester);
    await tester.tap(button('Duna'));
    await tester.pumpAndSettle();
    await tester.tap(stone('Lido'));
    await tester.pumpAndSettle();
    await closeReview(tester);
    await tester.tap(find.text('Duna'));
    await tester.pumpAndSettle();
    for (final name in ['Lendo', 'Lido', 'Lendo', 'Lido']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      await closeReview(tester);
      expect(find.text(hint), findsNothing);
    }
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(390, 844), 1.0),
    (const Size(800, 1280), 1.3),
  ]) {
    testWidgets('Pedras cabem em ${size.width} com fonte $scale', (
      tester,
    ) async {
      await openCategory(tester, size: size, textScale: scale);
      final screen = Offset.zero & size;
      // Na borda esquerda e na pedra, que fica à direita.
      for (final x in [4.0, size.width - 4]) {
        final y = tester.getCenter(find.byType(ItemStatusButton).first).dy;
        final gesture = await tester.startGesture(Offset(x, y));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();
        for (final name in names) {
          final rect = tester.getRect(stone(name));
          expect(screen.contains(rect.topLeft), isTrue);
          expect(screen.contains(rect.bottomRight), isTrue);
          expect(rect.contains(Offset(x, y)), isFalse);
        }
        // Em pé, para o lado que tem espaço.
        final [top, middle, bottom] = [
          for (final name in names) tester.getCenter(stone(name)),
        ];
        expect(top.dy < middle.dy && middle.dy < bottom.dy, isTrue);
        expect(middle.dx > top.dx, x < size.width / 2);
        await gesture.moveTo(const Offset(160, 560));
        await gesture.up();
        await tester.pumpAndSettle();
      }
    });
  }
}

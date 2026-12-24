import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_band_content.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

import '../../signed_in_app.dart';

void main() {
  setUp(() => LocalStorage.instance.load(inMemory: true));
  tearDown(Hive.close);

  Future<Category> addCategory(String name, {String color = 'blue'}) async {
    final category = Category.create(
      name: name,
      iconKey: 'book',
      colorKey: color,
    );
    await CategoryRepository().save(category);
    return category;
  }

  Future<Item> addItem(
    String name,
    Category category, {
    ItemStatus status = ItemStatus.onList,
    String? description,
    String? notes,
  }) async {
    final item = Item.create(
      name: name,
      categoryId: category.id,
      statusId: status.id,
      description: description,
      notes: notes,
    );
    await ItemRepository().save(item);
    return item;
  }

  Future<void> openHome(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is AppTextField && widget.label == label,
    ),
    matching: find.byType(EditableText),
  );

  testWidgets('Cria um item dentro da categoria', (tester) async {
    final books = await addCategory('Livros');
    await addCategory('Filmes');
    await openHome(tester);
    await tap(tester, find.text('Livros'));
    await tap(tester, find.text('Novo item'));

    await tap(tester, find.text('Salvar item'));
    expect(find.text('Dê um nome para o item.'), findsOneWidget);
    // Veio da categoria, então ela já está escolhida.
    expect(find.text('Escolha uma categoria.'), findsNothing);

    await tester.enterText(field('Nome'), ' Duna ');
    await tester.enterText(field('Descrição (opcional)'), 'Frank\nHerbert');
    await tap(tester, find.text('Curtindo'));
    await tap(tester, find.text('Salvar item'));

    expect(find.byType(ItemFormPage), findsNothing);
    expect(find.text('Duna'), findsOneWidget);
    expect(find.text('Frank Herbert'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
    final saved = ItemRepository().getAll().single;
    expect(saved.name, 'Duna');
    expect(saved.categoryId, books.id);
    expect(saved.status, ItemStatus.enjoying);
    expect(saved.notes, isNull);
  });

  testWidgets('Pela tela inicial, pede a categoria e deixa criar outra', (
    tester,
  ) async {
    await addCategory('Livros');
    await addCategory('Filmes');
    await openHome(tester);
    await tester.tap(find.text('Novo item'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Nome'), 'Kyoto');
    await tap(tester, find.text('Salvar item'));
    expect(find.text('Escolha uma categoria.'), findsOneWidget);
    expect(ItemRepository().getAll(), isEmpty);

    await tap(tester, find.text('Nova'));
    await tester.enterText(find.byType(TextFormField).first, 'Viagens');
    await tap(tester, find.text('Criar categoria'));
    // Volta com a nova escolhida e sem perder o nome digitado.
    expect(find.text('Escolha uma categoria.'), findsNothing);
    await tap(tester, find.text('Salvar item'));

    final travel = CategoryRepository().getAll().singleWhere(
      (category) => category.name == 'Viagens',
    );
    final saved = ItemRepository().getAll().single;
    expect(saved.name, 'Kyoto');
    expect(saved.categoryId, travel.id);
  });

  testWidgets('Troca o status nos detalhes e salva na hora', (tester) async {
    final books = await addCategory('Livros');
    await addItem('Duna', books);
    await openHome(tester);
    await tap(tester, find.text('Livros'));
    await tap(tester, find.text('Duna'));
    expect(find.byType(ItemPage), findsOneWidget);
    await tap(tester, find.text('Concluído'));
    expect(ItemRepository().getAll().single.status, ItemStatus.done);
  });

  testWidgets('Edita, muda de categoria e apaga a descrição', (tester) async {
    final books = await addCategory('Livros');
    final movies = await addCategory('Filmes');
    final item = await addItem('Duna', books, description: 'Do livro');
    await openHome(tester);
    await tap(tester, find.text('Livros'));
    await tap(tester, find.text('Duna'));
    await tap(tester, find.byTooltip('Editar item'));

    await tester.enterText(field('Nome'), 'Duna 2');
    await tester.enterText(field('Descrição (opcional)'), '  ');
    await tester.enterText(field('Observações (opcional)'), 'Ver no cinema');
    await tap(tester, find.text('Filmes'));
    await tap(tester, find.text('Salvar item'));

    expect(find.byType(ItemPage), findsOneWidget);
    expect(find.text('Duna 2'), findsOneWidget);
    expect(find.text('Descrição'), findsNothing);
    expect(find.text('Ver no cinema'), findsOneWidget);
    final saved = ItemRepository().getAll().single;
    expect(saved.id, item.id);
    expect(saved.categoryId, movies.id);
    expect(saved.description, isNull);
    expect(saved.sync.createdAt, item.sync.createdAt);
  });

  testWidgets('Excluir fecha a tela, e dá para desfazer', (tester) async {
    final books = await addCategory('Livros');
    await addItem('Duna', books);
    await addItem('Kindred', books);
    await openHome(tester);
    await tap(tester, find.text('Livros'));
    await tap(tester, find.text('Duna'));
    await tap(tester, find.byTooltip('Excluir item'));
    expect(find.byType(ItemPage), findsNothing);
    expect(find.text('Duna'), findsNothing);
    expect(ItemRepository().getAll().single.name, 'Kindred');

    // O aviso fica no lugar do botão.
    expect(find.text('Novo item').hitTestable(), findsNothing);
    await tap(tester, find.text('Desfazer'));
    expect(find.text('Duna').hitTestable(), findsOne);
    expect(ItemRepository().getAll(), hasLength(2));

    // O aviso some sozinho.
    await tap(tester, find.text('Duna'));
    await tap(tester, find.byTooltip('Excluir item'));
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Desfazer'), findsNothing);
    expect(find.text('Novo item').hitTestable(), findsOne);
    expect(ItemRepository().getAll().single.name, 'Kindred');
  });

  // Um estouro de layout faz o teste falhar sozinho.
  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(844, 390), 1.0),
    (const Size(1024, 1366), 1.0),
  ]) {
    testWidgets('Telas de item cabem em $size com fonte ${scale}x', (
      tester,
    ) async {
      final books = await addCategory('Categoria com um nome bem comprido');
      for (var i = 0; i < 12; i++) {
        await addItem(
          'Um item com nome realmente muito comprido $i',
          books,
          status: ItemStatus.defaults[i % 3],
          description: 'Uma descrição longa. ' * 12,
          notes: 'Observação longa. ' * 12,
        );
      }
      await openHome(tester, size: size, textScale: scale);
      await tap(tester, find.text(books.name));
      expect(find.byType(ItemBandContent), findsNWidgets(12));

      // O último fica livre do botão ao rolar até o fim.
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -9000),
      );
      await tester.pumpAndSettle();
      final last = find.byType(ItemBandContent).last;
      expect(
        tester.getBottomLeft(last).dy,
        lessThan(tester.getTopLeft(find.text('Novo item')).dy),
      );

      await tester.tap(last);
      await tester.pumpAndSettle();
      expect(find.byType(ItemPage), findsOneWidget);
      await tap(tester, find.byTooltip('Editar item'));
      expect(find.text('Editar item'), findsOneWidget);
    });
  }

  testWidgets('A última faixa termina inclinada, com qualquer quantidade', (
    tester,
  ) async {
    final books = await addCategory('Livros');
    await openHome(tester);
    await tap(tester, find.text('Livros'));
    for (var count = 1; count <= 9; count++) {
      await addItem('Item $count', books);
      await tester.pumpAndSettle();
      final bands = tester.widgetList<AppBand>(find.byType(AppBand)).toList();
      expect(bands, hasLength(count));
      expect(bands.last.closed, isTrue);
      expect(bands.where((band) => band.closed), hasLength(1));
      expect(
        tester.getSize(find.byType(AppBand).last),
        tester.getSize(find.byType(AppBand).first),
      );
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('Texto dos itens é legível em toda cor: ${brightness.name}', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        Theme(
          data: ThemeData(brightness: brightness),
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      for (final color in CategoryColor.values) {
        final ink = color.inkOnPage(context).computeLuminance();
        for (final index in [0, 1]) {
          final tint = color.tint(context, index);
          for (final background in [tint.base, tint.facet]) {
            final other = background.computeLuminance();
            final contrast =
                (math.max(ink, other) + .05) / (math.min(ink, other) + .05);
            expect(contrast, greaterThan(4.5), reason: '${color.name} $index');
          }
        }
      }
    });
  }

  test('Ordem: curtindo, na lista e concluído', () {
    final category = Category.create(
      name: 'Livros',
      iconKey: 'book',
      colorKey: 'blue',
    );
    final items = [
      for (final status in [
        ItemStatus.done,
        ItemStatus.onList,
        ItemStatus.enjoying,
      ])
        Item.create(
          name: status.id,
          categoryId: category.id,
          statusId: status.id,
        ),
    ];
    expect(
      CategorySummary(
        category: category,
        items: items,
      ).itemsIn(ItemOrder.status).map((item) => item.name),
      ['enjoying', 'onList', 'done'],
    );
  });
}

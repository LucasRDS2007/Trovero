import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_band_content.dart';
import 'package:trovero/features/items/views/widgets/item_tile.dart';
import 'package:trovero/shared/models/sync_info.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

import '../../l10n_pt.dart';
import '../../open_item.dart';
import '../../signed_in_app.dart';

void main() {
  setUp(() => LocalStorage.instance.load(inMemory: true));
  tearDown(Hive.close);

  const reading = ['Quero ler', 'Lendo', 'Lido'];
  var clock = DateTime.utc(2026);

  Future<Category> addCategory(
    String name, {
    String color = 'blue',
    List<String>? statusNames,
  }) async {
    final category = Category.create(
      name: name,
      iconKey: 'book',
      colorKey: color,
      statusNames: statusNames,
    );
    await CategoryRepository().save(category);
    return category;
  }

  /// Cada item é mais recente que o anterior.
  Future<void> addItem(
    String name,
    Category category, {
    ItemStatus status = ItemStatus.onList,
    String? description,
  }) async {
    clock = clock.add(const Duration(minutes: 1));
    await ItemRepository().save(
      Item.create(
        name: name,
        categoryId: category.id,
        statusId: status.id,
        description: description,
      ).withSync(SyncInfo(createdAt: clock, updatedAt: clock)),
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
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
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is AppTextField && widget.label == label,
    ),
    matching: find.byType(EditableText),
  );

  group('Status da categoria', () {
    testWidgets('Cria com nomes próprios e usa em todo lugar', (tester) async {
      await openHome(tester);
      await tap(tester, find.text('Crie sua primeira categoria'));
      await tester.enterText(field('Nome'), 'Livros');
      await tester.enterText(field('Antes de começar'), ' Quero ler ');
      await tester.enterText(field('Durante'), 'Lendo');
      await tester.enterText(field('Depois de terminar'), 'Lido');
      await tap(tester, find.text('Criar categoria'));
      expect(CategoryRepository().getAll().single.statusNames, reading);

      await tap(tester, find.text('Livros'));
      await tap(tester, find.text('Novo item'));
      expect(find.text('Na lista'), findsNothing);
      await tester.enterText(field('Nome'), 'Duna');
      await tap(tester, find.text('Lendo'));
      await tap(tester, find.text('Salvar item'));
      expect(find.text('Lendo'), findsOneWidget);

      await tap(tester, find.text('Duna'));
      await tap(tester, find.text('Lido'));
      // O item guarda o id de sempre.
      expect(ItemRepository().getAll().single.statusId, 'done');
    });

    testWidgets('Sem mudar, continua no padrão', (tester) async {
      await openHome(tester);
      await tap(tester, find.text('Crie sua primeira categoria'));
      await tester.enterText(field('Nome'), 'Livros');
      await tester.enterText(field('Durante'), 'Curtindo');
      await tap(tester, find.text('Criar categoria'));
      expect(CategoryRepository().getAll().single.statusNames, isNull);
    });

    testWidgets('Mudar só um mantém os outros, e dá para voltar atrás', (
      tester,
    ) async {
      final books = await addCategory('Livros');
      await addItem('Duna', books);
      await openHome(tester);
      await tap(tester, find.text('Livros'));
      await openMenu(tester);
      await tap(tester, find.text('Editar categoria'));
      await tester.enterText(field('Durante'), 'Lendo');
      await tap(tester, find.text('Salvar'));
      // Os padrões não são gravados: acompanham o idioma do app.
      expect(CategoryRepository().getAll().single.statusNames, [
        '',
        'Lendo',
        '',
      ]);

      await openMenu(tester);
      await tap(tester, find.text('Editar categoria'));
      expect(find.text('Lendo'), findsOneWidget);
      await tester.enterText(field('Durante'), '');
      await tap(tester, find.text('Salvar'));
      expect(CategoryRepository().getAll().single.statusNames, isNull);
    });

    testWidgets('Nome padrão gravado por versão antiga sai ao salvar', (
      tester,
    ) async {
      await addCategory(
        'Livros',
        statusNames: ['Na lista', 'Lendo', 'Concluído'],
      );
      await openHome(tester);
      await tap(tester, find.text('Livros'));
      await openMenu(tester);
      await tap(tester, find.text('Editar categoria'));
      await tap(tester, find.text('Salvar'));
      expect(CategoryRepository().getAll().single.statusNames, [
        '',
        'Lendo',
        '',
      ]);
    });

    testWidgets('Não aceita dois nomes iguais', (tester) async {
      await openHome(tester);
      await tap(tester, find.text('Crie sua primeira categoria'));
      await tester.enterText(field('Nome'), 'Livros');
      await tester.enterText(field('Antes de começar'), 'curtindo');
      await tap(tester, find.text('Criar categoria'));
      expect(
        find.text('Use um nome diferente para cada status.'),
        findsNWidgets(2),
      );
      expect(CategoryRepository().getAll(), isEmpty);
    });

    test('Categoria salva antes deste campo continua abrindo', () {
      final old = Category.create(
        name: 'L',
        iconKey: 'book',
        colorKey: 'blue',
      ).toMap()..remove('statusNames');
      expect(Category.fromMap(old).statusNames, isNull);
    });

    test('Resumo usa os nomes da categoria', () {
      final books = Category.create(
        name: 'Livros',
        iconKey: 'book',
        colorKey: 'blue',
        statusNames: reading,
      );
      String describe(List<ItemStatus> statuses) => CategorySummary(
        category: books,
        items: [
          for (final status in statuses)
            Item.create(
              name: 'Duna',
              categoryId: books.id,
              statusId: status.id,
            ),
        ],
      ).descriptionIn(l10nPt);

      expect(describe([ItemStatus.onList]), '1 item, quero ler');
      expect(
        describe([ItemStatus.onList, ItemStatus.enjoying]),
        '2 itens, lendo Duna',
      );
      expect(
        describe([ItemStatus.onList, ItemStatus.done]),
        '2 itens, 1 em "Quero ler"',
      );
      expect(
        describe([ItemStatus.done, ItemStatus.done]),
        '2 itens, tudo em "Lido"',
      );
    });
  });

  group('Ordem', () {
    testWidgets('Muda, é só daquela categoria e fica salva', (tester) async {
      final books = await addCategory('Livros');
      final movies = await addCategory('Filmes');
      await addItem('Ávila', books);
      await addItem('casa', books, status: ItemStatus.done);
      await addItem('Zorro', books, status: ItemStatus.enjoying);
      await addItem('Um', movies);
      await addItem('Dois', movies);

      List<String> names() => [
        for (final band in tester.widgetList<ItemBandContent>(
          find.byType(ItemBandContent),
        ))
          band.item.name,
      ];

      await openHome(tester);
      await tap(tester, find.text('Livros'));
      expect(names(), ['Zorro', 'Ávila', 'casa']);
      await tap(tester, find.byTooltip('Mudar ordem'));
      await tap(tester, find.text('Nome'));
      expect(names(), ['Ávila', 'casa', 'Zorro']);

      await openHome(tester);
      await tap(tester, find.text('Livros'));
      expect(names(), ['Ávila', 'casa', 'Zorro']);
      await tap(tester, find.byTooltip('Mudar ordem'));
      await tap(tester, find.text('Mais recentes'));
      expect(names(), ['Zorro', 'casa', 'Ávila']);

      await tap(tester, find.byTooltip('Voltar'));
      await tap(tester, find.text('Filmes'));
      expect(names(), ['Dois', 'Um']);
    });
  });

  group('Busca', () {
    List<String> names(WidgetTester tester) => [
      for (final tile in tester.widgetList<ItemTile>(find.byType(ItemTile)))
        tile.item.name,
    ];

    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
    }

    testWidgets('Procura no nome e na descrição, sem acentos', (tester) async {
      final books = await addCategory('Livros', statusNames: reading);
      final food = await addCategory('Restaurantes', color: 'orange');
      await addItem('Pão de Açúcar', food);
      await addItem('Duna', books, description: 'Comprar com o pão');
      await addItem('Kindred', books, status: ItemStatus.enjoying);
      await openHome(tester);
      await tap(tester, find.byTooltip('Buscar em tudo'));
      expect(names(tester), ['Kindred', 'Duna', 'Pão de Açúcar']);

      await search(tester, 'PAO');
      // Achado pelo nome vem antes, mesmo sendo mais antigo.
      expect(names(tester), ['Pão de Açúcar', 'Duna']);
      await search(tester, 'acucar  pão');
      expect(names(tester), ['Pão de Açúcar']);
      await search(tester, 'xyz');
      expect(names(tester), isEmpty);
      expect(find.textContaining('Nada encontrado'), findsOneWidget);
      await tap(tester, find.byTooltip('Limpar busca'));
      expect(names(tester), hasLength(3));
    });

    testWidgets('Filtra por status e categoria', (tester) async {
      final books = await addCategory('Livros', statusNames: reading);
      final movies = await addCategory('Filmes', color: 'red');
      await addItem('Duna', books, status: ItemStatus.enjoying);
      await addItem('Kindred', books);
      await addItem('Matrix', movies, status: ItemStatus.enjoying);
      await openHome(tester);
      await tap(tester, find.byTooltip('Buscar em tudo'));

      await tap(tester, find.text('Curtindo'));
      expect(names(tester), ['Matrix', 'Duna']);
      await tap(tester, find.text('Livros'));
      expect(names(tester), ['Duna']);
      // Com uma categoria só, o filtro mostra os nomes dela.
      await tap(tester, find.text('Lendo'));
      expect(names(tester), ['Kindred', 'Duna']);
      await tap(tester, find.text('Livros'));
      expect(names(tester), hasLength(3));
    });

    testWidgets('Abre o item e, se ele mudar, a busca acompanha', (
      tester,
    ) async {
      final books = await addCategory('Livros');
      await addItem('Duna', books);
      await openHome(tester);
      await tap(tester, find.byTooltip('Buscar em tudo'));
      await tap(tester, find.text('Duna'));
      expect(find.byType(ItemPage), findsOneWidget);
      await openMenu(tester);
      await tap(tester, find.text('Excluir item'));
      expect(
        find.text('Você ainda não tem itens para buscar.'),
        findsOneWidget,
      );
    });
  });

  // Um estouro de layout faz o teste falhar sozinho.
  for (final (size, scale) in [
    (const Size(320, 568), 2.0),
    (const Size(1024, 1366), 1.0),
  ]) {
    testWidgets('Cabe em $size com fonte ${scale}x', (tester) async {
      final books = await addCategory(
        'Categoria com um nome bem comprido',
        statusNames: [
          'Quero muito assistir',
          'Estou assistindo já',
          'Já vi tudo',
        ],
      );
      for (var i = 0; i < 14; i++) {
        await addItem('Um item com nome bem comprido $i', books);
      }
      await openHome(tester, size: size, textScale: scale);
      await tap(tester, find.byTooltip('Buscar em tudo'));
      await tap(tester, find.byType(ItemTile).first);
      await openMenu(tester);
      await tap(tester, find.text('Editar item'));
      await tap(tester, find.byTooltip('Fechar'));
      await tap(tester, find.byTooltip('Voltar'));
      // O cabeçalho da busca rola junto com a lista.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Voltar'));
      await tap(tester, find.text(books.name));
      await tap(tester, find.byTooltip('Mudar ordem'));
      await tap(tester, find.text('Nome'));
      await openMenu(tester);
      await tap(tester, find.text('Editar categoria'));
      await tester.ensureVisible(field('Depois de terminar'));
      await tester.pumpAndSettle();
      expect(find.text('Já vi tudo'), findsOneWidget);
    });
  }
}

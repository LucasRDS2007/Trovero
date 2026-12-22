import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/categories/views/category_page.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/main.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';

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
    await tester.pumpWidget(const MainApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Entrar'));
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('Cria a primeira categoria a partir da tela vazia', (
    tester,
  ) async {
    await openHome(tester);
    await tap(tester, find.text('Crie sua primeira categoria'));

    // Sem nome, não salva.
    await tap(tester, find.text('Criar categoria'));
    expect(find.text('Dê um nome para a categoria.'), findsOneWidget);
    expect(CategoryRepository().getAll(), isEmpty);

    await tester.enterText(find.byType(TextFormField).first, '  Músicas ');
    await tap(tester, find.bySemanticsLabel('Música'));
    await tap(tester, find.bySemanticsLabel('Quartzo-rosa'));
    expect(find.text('Quartzo-rosa'), findsOneWidget);
    await tap(tester, find.text('Criar categoria'));

    expect(find.text('Músicas'), findsOneWidget);
    expect(find.text('Nenhum item'), findsOneWidget);
    final saved = CategoryRepository().getAll().single;
    expect(saved.name, 'Músicas');
    expect(saved.iconKey, 'music');
    expect(saved.colorKey, 'pink');
    expect(saved.sync.isPending, isTrue);
  });

  testWidgets('Edita mantendo o mesmo registro', (tester) async {
    final original = await addCategory('Livros');
    await openHome(tester);
    await tap(tester, find.text('Livros'));
    await tap(tester, find.byTooltip('Editar categoria'));
    await tester.enterText(find.byType(TextFormField).first, 'Leituras');
    await tap(tester, find.text('Salvar'));

    expect(find.byType(CategoryPage), findsOneWidget);
    expect(find.text('Leituras'), findsOneWidget);
    final saved = CategoryRepository().getAll().single;
    expect(saved.id, original.id);
    expect(saved.colorKey, original.colorKey);
    expect(saved.sync.createdAt, original.sync.createdAt);
  });

  testWidgets('Excluir pede confirmação e leva os itens junto', (tester) async {
    final books = await addCategory('Livros');
    final movies = await addCategory('Filmes', color: 'red');
    final items = ItemRepository();
    await items.save(Item.create(name: 'Duna', categoryId: books.id));
    await items.save(Item.create(name: 'Kindred', categoryId: books.id));
    await items.save(Item.create(name: 'Interestelar', categoryId: movies.id));
    await openHome(tester);

    await tap(tester, find.text('Livros'));
    await tap(tester, find.byTooltip('Excluir categoria'));
    expect(find.textContaining('Os 2 itens desta categoria'), findsOneWidget);
    await tap(tester, find.text('Cancelar'));
    expect(CategoryRepository().getAll(), hasLength(2));

    await tap(tester, find.byTooltip('Excluir categoria'));
    await tap(tester, find.text('Excluir categoria e itens'));
    expect(find.byType(CategoryPage), findsNothing);
    expect(find.text('Livros'), findsNothing);
    expect(items.getAll().single.name, 'Interestelar');
    // O registro continua salvo, marcado, para avisar a nuvem.
    expect(LocalStorage.instance.categories.length, 2);
  });

  testWidgets('A barra de baixo troca de área e volta de uma categoria', (
    tester,
  ) async {
    await addCategory('Livros');
    await openHome(tester);
    await tap(tester, find.text('Livros'));
    await tap(tester, find.text('Perfil'));
    expect(find.byType(CategoryPage), findsNothing);
    expect(find.text('Aparência'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Livros'), findsOneWidget);
  });

  // Um estouro de layout faz o teste falhar sozinho.
  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(844, 390), 1.0),
    (const Size(1024, 1366), 1.0),
  ]) {
    testWidgets('Telas cabem em $size com fonte ${scale}x', (tester) async {
      await openHome(tester, size: size, textScale: scale);
      for (var i = 0; i < 14; i++) {
        await addCategory('Categoria com um nome bem comprido $i');
      }
      await tester.pumpAndSettle();
      expect(find.byType(AppBand), findsNWidgets(14));

      // A última fica livre da barra e do botão ao rolar até o fim.
      final last = find.text(CategoryRepository().getAll().last.name);
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -9000),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(last).dy,
        lessThan(tester.getTopLeft(find.text('Novo item')).dy),
      );

      await tap(tester, last);
      await tap(tester, find.byTooltip('Editar categoria'));
      expect(find.text('Editar categoria'), findsOneWidget);
      await tap(tester, find.byTooltip('Fechar'));
      await tap(tester, find.byTooltip('Excluir categoria'));
      expect(find.text('Cancelar'), findsOneWidget);
    });
  }

  testWidgets('Título grande diminui sem quebrar a palavra', (tester) async {
    await addCategory('Restaurantes');
    await openHome(tester, size: const Size(320, 568), textScale: 1.5);
    await tap(tester, find.text('Restaurantes'));

    final title = tester.renderObject<RenderParagraph>(
      find.text('Restaurantes'),
    );
    final boxes = title.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: 12),
    );
    expect(boxes.map((box) => box.top).toSet(), hasLength(1));
  });

  group('Dados', () {
    test('Resumo da categoria', () {
      final category = Category.create(
        name: 'Livros',
        iconKey: 'book',
        colorKey: 'blue',
      );
      Item item(String name, ItemStatus status) =>
          Item.create(name: name, categoryId: category.id, statusId: status.id);
      String describe(List<Item> items) =>
          CategorySummary(category: category, items: items).description;

      final duna = item('Duna', ItemStatus.enjoying);
      final kindred = item('Kindred', ItemStatus.onList);
      final hobbit = item('O Hobbit', ItemStatus.done);
      expect(describe([]), 'Nenhum item');
      expect(describe([kindred, duna]), '2 itens, curtindo Duna');
      expect(describe([kindred, hobbit]), '2 itens, 1 na lista');
      expect(describe([hobbit]), '1 item, concluído');
      expect(describe([kindred]), '1 item, na lista');
      expect(describe([kindred, kindred]), '2 itens, todos na lista');
    });

    test('Item volta igual depois de salvo', () {
      final item = Item.create(
        name: ' Ver o pôr do sol ',
        collectionIds: ['ferias'],
        notes: 'Levar casaco',
        image: const ImageRef(source: ImageSource.gallery, fileName: 'a.jpg'),
      );
      final restored = Item.fromMap(item.toMap());
      expect(restored.toMap(), item.toMap());
      expect(restored.name, 'Ver o pôr do sol');
      expect(restored.categoryId, isNull);
      expect(restored.statusId, ItemStatus.onList.id);
    });

    test('Cor desconhecida não quebra o app', () {
      expect(CategoryColor.fromKey('inexistente'), CategoryColor.aqua);
    });
  });
}

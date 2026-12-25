import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_taps.dart';
import 'package:trovero/features/items/views/widgets/item_wanted_icon.dart';
import 'package:trovero/shared/storage/local_storage.dart';

import '../../open_item.dart';
import '../../signed_in_app.dart';

void main() {
  late Category category;

  setUp(() async {
    await LocalStorage.instance.load(inMemory: true);
    category = Category.create(
      name: 'Séries',
      iconKey: 'film',
      colorKey: 'blue',
    );
    await CategoryRepository().save(category);
  });
  tearDown(Hive.close);

  Item create(String name, String statusId, {bool isWanted = false}) =>
      Item.create(
        name: name,
        categoryId: category.id,
        statusId: statusId,
        description: 'Descrição de $name',
        isWanted: isWanted,
      );

  Item saved(String name) =>
      ItemRepository().getAll().firstWhere((item) => item.name == name);

  Future<void> openCategory(WidgetTester tester) async {
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Séries'));
    await tester.pumpAndSettle();
  }

  test('Quero muito vem primeiro só entre os itens Na lista', () {
    final items = [
      create('Lista', 'onList'),
      create('Concluído', 'done'),
      create('Concluído marcado', 'done', isWanted: true),
      create('Marcado', 'onList', isWanted: true),
      create('Curtindo', 'enjoying'),
    ];
    expect(ItemOrder.status.sort(items).map((item) => item.name), [
      'Curtindo',
      'Marcado',
      'Lista',
      'Concluído',
      'Concluído marcado',
    ]);
  });

  testWidgets('Dois toques marcam Quero muito, e um abre o item', (
    tester,
  ) async {
    await ItemRepository().save(create('Dark', 'onList'));
    await openCategory(tester);

    await tester.tap(find.text('Dark'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Dark'));
    await tester.pump(ItemTaps.doubleTapWindow);
    await tester.pumpAndSettle();
    expect(find.byType(ItemPage), findsNothing);
    expect(saved('Dark').isWanted, isTrue);
    expect(find.byType(ItemWantedIcon), findsOneWidget);

    await openItem(tester, 'Dark');
    expect(find.byType(ItemPage), findsOneWidget);
    await tester.tap(find.text('Quero muito'));
    await tester.pumpAndSettle();
    expect(saved('Dark').isWanted, isFalse);
  });

  testWidgets('Onde parei só aparece na categoria que guarda', (tester) async {
    await ItemRepository().save(create('Dark', 'enjoying'));
    await openCategory(tester);
    await openItem(tester, 'Dark');
    expect(find.text('Anotar onde parei'), findsNothing);

    await CategoryRepository().save(
      category.edited(
        name: category.name,
        iconKey: category.iconKey,
        colorKey: category.colorKey,
        statusNames: null,
        tracksProgress: true,
      ),
    );
    await openCategory(tester);
    await openItem(tester, 'Dark');
    await tester.tap(find.text('Anotar onde parei'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' T2 E5 ');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(saved('Dark').progress, 'T2 E5');

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('T2 E5'), findsOneWidget);
    expect(find.text('Descrição de Dark'), findsNothing);
  });
}

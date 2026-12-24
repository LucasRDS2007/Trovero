import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/models/item_review.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_band_content.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_picker.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_stone.dart';
import 'package:trovero/features/items/views/widgets/item_review_section.dart';
import 'package:trovero/features/items/views/widgets/item_status_button.dart';
import 'package:trovero/features/items/views/widgets/item_status_wheel.dart';
import 'package:trovero/features/sync/models/cloud_row.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/utils.dart';

import '../../l10n_pt.dart';
import '../../signed_in_app.dart';

void main() {
  late Category books;

  setUp(() async {
    await LocalStorage.instance.load(inMemory: true);
    books = Category.create(name: 'Livros', iconKey: 'book', colorKey: 'blue');
    await CategoryRepository().save(books);
    await ItemRepository().save(
      Item.create(name: 'Duna', categoryId: books.id),
    );
  });
  tearDown(Hive.close);

  Item duna() =>
      ItemRepository().getAll().firstWhere((item) => item.name == 'Duna');
  final sheet = find.text('Como foi?');

  Finder label(String text) => find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == text,
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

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
    await tap(tester, find.text('Livros'));
  }

  /// Escolhe um status pela meia-lua.
  Future<void> choose(WidgetTester tester, String status) async {
    await tester.tap(find.byType(ItemStatusButton));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(ItemStatusWheel),
        matching: label(status),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('O dia de conclusão entra uma vez e vai e volta da nuvem', () {
    final done = Item.create(
      name: 'Duna',
      categoryId: books.id,
    ).withStatus(ItemStatus.done);
    expect(done.review!.doneOn, ItemReview.today);

    final old = done.withReview(
      ItemReview(rating: 4, comment: 'Ótimo', doneOn: DateTime(2020, 3, 9)),
    );
    final again = old
        .withStatus(ItemStatus.enjoying)
        .withStatus(ItemStatus.done);
    final row = CloudRow.fromRecord(again.toMap(), 'x');
    expect(row['review'], {
      'rating': 4,
      'comment': 'Ótimo',
      'doneOn': '2020-03-09',
    });
    expect(
      Item.fromMap(CloudRow.toRecord(row)).review!.doneOn,
      DateTime(2020, 3, 9),
    );
  });

  testWidgets('Ordena pela reação, da melhor para a pior', (tester) async {
    for (final (name, rating) in [('Emma', 1), ('Ubik', 5), ('Kindred', 3)]) {
      final item = Item.create(name: name, categoryId: books.id);
      await ItemRepository().save(
        item.withStatus(ItemStatus.done).withReview(ItemReview(rating: rating)),
      );
    }
    await openCategory(tester);
    await tap(tester, find.byTooltip('Mudar ordem'));
    await tap(tester, find.text('Reação'));
    expect(
      [
        for (final band in tester.widgetList<ItemBandContent>(
          find.byType(ItemBandContent),
        ))
          band.item.name,
      ],
      ['Ubik', 'Kindred', 'Emma', 'Duna'],
    );
  });

  testWidgets('Concluir pela lista abre o painel e salva a reação', (
    tester,
  ) async {
    await openCategory(tester);
    await choose(tester, 'Concluído');
    expect(sheet, findsOneWidget);
    expect(
      find.text('Concluído em ${Utils.data(ItemReview.today)}'),
      findsOneWidget,
    );

    await tap(tester, label('Gostei'));
    await tester.enterText(find.byType(EditableText), ' Muito bom ');
    await tap(tester, find.text('Salvar'));
    expect(sheet, findsNothing);
    expect(duna().reaction, ItemReaction.liked);
    expect(duna().review!.comment, 'Muito bom');
    expect(label('Status: Concluído, Gostei'), findsOneWidget);
    expect(find.text('Concluído'), findsOneWidget);

    // Nos detalhes, dá para ver e mudar.
    await tap(tester, find.text('Duna'));
    expect(find.text('Muito bom'), findsOneWidget);
    await tap(tester, find.byType(ItemReviewSection));
    await tap(tester, label('Gostei'));
    await tap(tester, find.byTooltip('Tirar data'));
    expect(find.text('Adicionar data'), findsOneWidget);
    await tap(tester, find.text('Salvar'));
    expect(duna().reaction, isNull);
    expect(duna().review!.doneOn, isNull);
  });

  testWidgets('Arrastar passa pelas reações até a joia', (tester) async {
    await openCategory(tester);
    await choose(tester, 'Concluído');
    expect(find.text('Arraste para lapidar'), findsOneWidget);

    final track = tester.getRect(find.byType(ItemReactionPicker));
    final gesture = await tester.startGesture(
      track.centerLeft + const Offset(20, 0),
    );
    final seen = <String>{};
    for (var x = 20.0; x < track.width + 60; x += 15) {
      await gesture.moveBy(const Offset(15, 0));
      await tester.pump();
      // A pedra anterior não fica por baixo da nova.
      expect(
        find.descendant(
          of: find.byType(ItemReactionStone),
          matching: find.byType(ItemReactionIcon),
        ),
        findsOneWidget,
      );
      for (final reaction in ItemReaction.values) {
        if (find.text(reaction.labelIn(l10nPt)).evaluate().isNotEmpty) {
          seen.add(reaction.labelIn(l10nPt));
        }
      }
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(seen, [
      for (final reaction in ItemReaction.values) reaction.labelIn(l10nPt),
    ]);
    await tap(tester, find.text('Salvar'));
    expect(duna().reaction, ItemReaction.loved);
  });

  testWidgets('Fechar o painel mantém o item concluído', (tester) async {
    await openCategory(tester);
    await choose(tester, 'Concluído');
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(duna().status, ItemStatus.done);
    expect(duna().reaction, isNull);
  });

  testWidgets('Sair de Concluído esconde a reação e voltar a traz', (
    tester,
  ) async {
    await ItemRepository().save(
      duna()
          .withStatus(ItemStatus.done)
          .withReview(const ItemReview(rating: 5)),
    );
    await openCategory(tester);
    expect(label('Status: Concluído, Joia rara'), findsOneWidget);
    await choose(tester, 'Na lista');
    expect(sheet, findsNothing);
    expect(label('Status: Na lista'), findsOneWidget);
    expect(duna().review!.rating, 5);
    await choose(tester, 'Concluído');
    expect(duna().reaction, ItemReaction.loved);
  });

  testWidgets('O calendário é em português e muda a data', (tester) async {
    await openCategory(tester);
    await tap(tester, find.text('Duna'));
    await tap(tester, find.text('Concluído'));
    // A mesma data já aparece nos detalhes, atrás do painel.
    await tap(
      tester,
      find.text('Concluído em ${Utils.data(ItemReview.today)}').last,
    );
    expect(find.text('Quando foi?'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
    await tap(tester, find.byTooltip('Mês anterior'));
    await tap(tester, find.text('15'));
    await tap(tester, find.text('OK'));
    await tap(tester, find.text('Salvar'));
    final now = DateTime.now();
    expect(duna().review!.doneOn, DateTime(now.year, now.month - 1, 15));
  });

  testWidgets('Item novo já concluído também abre o painel', (tester) async {
    await openCategory(tester);
    await tap(tester, find.text('Novo item'));
    await tester.enterText(find.byType(EditableText).first, 'Emma');
    await tap(tester, find.text('Concluído'));
    await tap(tester, find.text('Salvar item'));
    expect(sheet, findsOneWidget);
    await tap(tester, label('Não curti'));
    await tap(tester, find.text('Salvar'));
    expect(
      ItemRepository().getAll().firstWhere((i) => i.name == 'Emma').reaction,
      ItemReaction.disliked,
    );
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(800, 1280), 1.3),
  ]) {
    testWidgets('Cabe em ${size.width} com fonte $scale e teclado', (
      tester,
    ) async {
      await openCategory(tester, size: size, textScale: scale);
      await choose(tester, 'Concluído');
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await tap(tester, label('Joia rara'));
      await tap(tester, find.text('Salvar'));
      expect(duna().reaction, ItemReaction.loved);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await tap(tester, find.text('Duna'));
      expect(find.byType(ItemReviewSection), findsOneWidget);
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_review.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_review_sheet.dart';
import 'package:trovero/features/journal/models/journal.dart';
import 'package:trovero/features/journal/views/journal_page.dart';
import 'package:trovero/shared/storage/local_storage.dart';

import '../../signed_in_app.dart';

void main() {
  final thisYear = DateTime.now().year;

  Item done(String name, {String? categoryId, DateTime? on, int? rating}) =>
      Item.create(
        name: name,
        categoryId: categoryId,
        collectionIds: categoryId == null ? ['ferias'] : const [],
        statusId: 'done',
      ).withReview(ItemReview(rating: rating, doneOn: on));

  test('Separa por ano, mês e categoria, e deixa os sem data de fora', () {
    final journal = Journal([
      done('Duna', categoryId: 'livros', on: DateTime(2026, 12, 3)),
      done('Ubik', categoryId: 'livros', on: DateTime(2026, 12, 20)),
      done('Alien', categoryId: 'filmes', on: DateTime(2026, 2, 1)),
      done('Emma', categoryId: 'livros', on: DateTime(2024, 5, 9)),
      done('Heat', categoryId: 'filmes'),
      Item.create(name: 'Dark', categoryId: 'filmes', statusId: 'enjoying'),
    ], today: DateTime(2026, 12, 25));

    final year = journal.current;
    expect(
      [
        for (final (:month, :items) in year.months)
          (month.month, [for (final item in items) item.name]),
      ].toString(),
      '[(12, [Ubik, Duna]), (2, [Alien])]',
    );
    expect(year.categories.first, (categoryId: 'livros', count: 2));
    expect(journal.undated.single.name, 'Heat');
    expect(journal.enjoyingCount, 1);
    expect(journal.years, containsAll([2024, 2026]));
    expect(journal.of(2024).done.single.name, 'Emma');
  });

  group('Na tela', () {
    setUp(() => LocalStorage.instance.load(inMemory: true));
    tearDown(Hive.close);

    Future<void> openJournal(WidgetTester tester) async {
      await tester.pumpWidget(signedInApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Suas joias'));
      await tester.pumpAndSettle();
      expect(find.byType(JournalPage), findsOneWidget);
    }

    testWidgets('Sem nada concluído, convida a ir para as categorias', (
      tester,
    ) async {
      await openJournal(tester);
      await tester.tap(find.text('Sua primeira joia vem aí'));
      await tester.pumpAndSettle();
      expect(find.byType(JournalPage), findsNothing);
      expect(find.text('Categorias'), findsNWidgets(2));
    });

    for (final (size, scale) in [
      (const Size(360, 740), 1.0),
      (const Size(320, 568), 2.0),
    ]) {
      testWidgets('Troca de ano, abre um item e data outro em $size, '
          'fonte ${scale}x', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        final books = Category.create(
          name: 'Livros',
          iconKey: 'book',
          colorKey: 'purple',
        );
        await CategoryRepository().save(books);
        for (final item in [
          done('Duna', categoryId: books.id, on: DateTime(thisYear), rating: 5),
          done('Avulso', on: DateTime(thisYear), rating: 2),
          done('Emma', categoryId: books.id, on: DateTime(thisYear - 1)),
          done('Heat', categoryId: books.id),
        ]) {
          await ItemRepository().save(item);
        }
        await openJournal(tester);
        final list = find.byType(Scrollable).first;

        // O sem data fica no fim, e tocar nele abre o "Como foi?".
        await tester.scrollUntilVisible(
          find.text('Heat'),
          200,
          scrollable: list,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Heat'));
        await tester.pumpAndSettle();
        expect(find.byType(ItemReviewSheet), findsOneWidget);
        Navigator.pop(tester.element(find.byType(ItemReviewSheet)));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.byTooltip('Ano anterior'),
          -200,
          scrollable: list,
        );
        await tester.pumpAndSettle();
        // Sem ano seguinte, a seta não aceita toque.
        expect(find.byTooltip('Próximo ano').hitTestable(), findsNothing);
        await tester.tap(find.byTooltip('Ano anterior'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Emma'),
          200,
          scrollable: list,
        );
        await tester.pumpAndSettle();
        expect(find.text('Heat'), findsNothing);
        await tester.tap(find.text('Emma'));
        await tester.pumpAndSettle();
        expect(find.byType(ItemPage), findsOneWidget);
      });
    }
  });
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/shared/storage/settings_repository.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/collections/models/collection_repository.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_status_area.dart';
import 'package:trovero/features/items/views/widgets/item_status_button.dart';
import 'package:trovero/features/items/views/widgets/item_status_wheel.dart';
import 'package:trovero/features/tutorial/views/tutorial_page.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_invite_band.dart';

import '../../fake_cloud_repository.dart';
import '../../signed_in_app.dart';

void main() {
  setUp(() => LocalStorage.instance.load(inMemory: true));
  tearDown(Hive.close);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(signedInApp(null, null, null, null, true));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target.last);
    await tester.pumpAndSettle();
  }

  Future<void> createCategory(WidgetTester tester) async {
    await tap(tester, find.text('Vamos treinar'));
    await tap(tester, find.byType(AppInviteBand));
    await tester.enterText(find.byType(EditableText).first, 'Filmes');
    await tap(tester, find.text('Criar categoria'));
  }

  for (final keeps in [true, false]) {
    testWidgets(
      'Percorre as telas do app e ${keeps ? 'guarda' : 'descarta'} tudo no fim',
      (tester) async {
        await open(tester);
        await createCategory(tester);

        // Só o que o passo pede responde ao toque.
        await tester.tap(find.text('Perfil').last, warnIfMissed: false);
        await tester.tap(find.byTooltip('Nova categoria'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Toque em Filmes'), findsOne);
        expect(find.text('Livros'), findsOne);
        expect(find.text('Lugares'), findsOne);

        await tap(tester, find.text('Filmes'));
        await tap(tester, find.text('Novo item'));
        await tester.enterText(find.byType(EditableText).first, 'Duna');
        await tap(tester, find.text('Salvar item'));

        await tap(tester, find.byType(ItemStatusButton));
        await tap(tester, find.text('Concluído'));
        // A avaliação confundiria quem ainda está aprendendo.
        expect(find.text('Como foi?'), findsNothing);

        await tap(tester, find.text('Coleções'));
        await tap(tester, find.byType(AppInviteBand));
        await tester.enterText(find.byType(EditableText).first, 'Férias');
        await tap(tester, find.text('Criar coleção'));
        await tap(tester, find.text('Férias'));
        await tap(tester, find.text('Adicionar itens'));
        await tap(tester, find.text('Duna'));
        await tap(tester, find.text('Adicionar 1 item'));

        // Com um item só, a coleção não mostra para que serve.
        expect(find.textContaining('Falta mais um'), findsOne);
        await tap(tester, find.text('Adicionar itens'));
        await tap(tester, find.text('Dom Casmurro'));
        await tap(tester, find.text('Adicionar 1 item'));
        expect(find.text('Pronto!'), findsOne);

        // Nada chega à conta até a pessoa decidir.
        expect(CategoryRepository().isEmpty, isTrue);
        expect(ItemRepository().isEmpty, isTrue);
        expect(CollectionRepository().isEmpty, isTrue);

        await tap(
          tester,
          find.text(keeps ? 'Guardar o que criei' : 'Sair sem guardar'),
        );
        expect(find.byType(TutorialPage), findsNothing);
        if (!keeps) {
          expect(CategoryRepository().isEmpty, isTrue);
          expect(ItemRepository().isEmpty, isTrue);
          expect(CollectionRepository().isEmpty, isTrue);
          return;
        }
        // Os exemplos não vão junto.
        final item = ItemRepository().getAll().single;
        expect(item.name, 'Duna');
        expect(item.status, ItemStatus.done);
        expect(item.categoryId, CategoryRepository().getAll().single.id);
        expect(item.collectionIds, [CollectionRepository().getAll().single.id]);
        expect(find.text('Tudo guardado na sua conta.'), findsOne);
      },
    );
  }

  testWidgets('Em Como usar, o gesto é treinado sem mexer na conta', (
    tester,
  ) async {
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
    await tap(tester, find.text('Perfil'));
    await tester.ensureVisible(find.text('Como usar o Trovero'));
    await tap(tester, find.text('Como usar o Trovero'));
    await tap(tester, find.text('Mudar o status'));
    await tester.ensureVisible(find.byType(ItemStatusButton).last);
    await tester.pumpAndSettle();
    await tap(tester, find.byType(ItemStatusButton));
    await tap(tester, find.text('Concluído'));

    expect(find.byType(ItemStatusButton), findsNWidgets(2));
    expect(find.text('Concluído'), findsOne);
    expect(find.text('Como foi?'), findsNothing);
    expect(ItemRepository().isEmpty, isTrue);
  });

  testWidgets('Abre sozinho uma vez só, mesmo para quem pula', (tester) async {
    await open(tester);
    await tap(tester, find.text('Pular'));
    expect(find.byType(TutorialPage), findsNothing);

    await open(tester);
    expect(find.byType(TutorialPage), findsNothing);
  });

  testWidgets('Com internet lenta, quem abre outra tela antes ainda vê', (
    tester,
  ) async {
    final answer = Completer<void>();
    final cloud = FakeCloudRepository()..beforePull = () => answer.future;
    await tester.pumpWidget(signedInApp(null, cloud, null, null, true));
    await tester.pump(const Duration(seconds: 1));
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(navigator.pushNamed(CategoryFormPage.route));
    await tester.pump(const Duration(seconds: 1));
    answer.complete();
    await tester.pumpAndSettle();
    expect(find.byType(TutorialPage), findsNothing);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(TutorialPage), findsOneWidget);
    // Se o app for fechado aqui, o tutorial volta na próxima vez.
    expect(SettingsRepository().hasSeenTutorial, isFalse);
  });

  testWidgets('Quem já tem algo salvo não vê', (tester) async {
    await CategoryRepository().save(
      Category.create(name: 'Livros', iconKey: 'book', colorKey: 'green'),
    );
    await open(tester);
    expect(find.byType(TutorialPage), findsNothing);
  });

  testWidgets('O voltar anda pelas telas do treino, e o guia acompanha', (
    tester,
  ) async {
    await open(tester);
    await createCategory(tester);
    await tap(tester, find.text('Filmes'));
    // O leitor de tela também alcança o guia.
    expect(find.semantics.byLabel('Pular'), findsOne);
    expect(find.text('Toque em Novo item'), findsOne);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Toque em Filmes'), findsOne);

    // Sair agora perderia o que ela já criou.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Cancelar'));
    expect(find.text('Toque em Filmes'), findsOne);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(AppButton, 'Sair do tutorial'));
    expect(find.byType(TutorialPage), findsNothing);
  });

  testWidgets('Com o item em outra categoria, o guia leva até ele', (
    tester,
  ) async {
    await open(tester);
    await createCategory(tester);
    await tap(tester, find.text('Filmes'));
    await tap(tester, find.text('Novo item'));
    await tester.enterText(find.byType(EditableText).first, 'Duna');
    await tap(tester, find.text('Livros'));
    await tap(tester, find.text('Salvar item'));

    await tap(tester, find.text('Categorias'));
    await tap(tester, find.text('Livros'));
    expect(find.text('Toque na pedra'), findsOne);

    Finder stoneOf(String name) => find.descendant(
      of: find.ancestor(
        of: find.text(name),
        matching: find.byType(ItemStatusArea),
      ),
      matching: find.byType(ItemStatusButton),
    );
    // O item de exemplo, que vem antes na lista, não conta.
    await tester.tap(stoneOf('O Pequeno Príncipe'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(ItemStatusWheel), findsNothing);
    await tap(tester, stoneOf('Duna'));
    await tap(tester, find.text('Concluído'));
    expect(find.text('Toque em Coleções'), findsOne);
  });
}

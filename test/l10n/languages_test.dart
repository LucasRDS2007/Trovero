import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:trovero/features/auth/views/login_page.dart';
import 'package:trovero/features/auth/views/sign_up_page.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_repository.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/collections/views/collection_form_page.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_repository.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/search/views/search_page.dart';
import 'package:trovero/features/tutorial/models/app_tip.dart';
import 'package:trovero/features/tutorial/views/how_to_use_page.dart';
import 'package:trovero/features/tutorial/views/tip_page.dart';
import 'package:trovero/features/tutorial/views/tutorial_page.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/storage/settings_repository.dart';

import '../fake_auth_repository.dart';
import '../signed_in_app.dart';

void main() {
  Map<String, dynamic> read(String code) =>
      jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
          as Map<String, dynamic>;
  Iterable<String> keysOf(Map<String, dynamic> arb) =>
      arb.keys.where((key) => !key.startsWith('@'));
  final codes = [
    for (final locale in AppLocalizations.supportedLocales) locale.languageCode,
  ];

  group('Arquivos de texto', () {
    final portuguese = read('pt');

    /// Os nomes entre chaves, sem os textos dentro do plural.
    Set<String> placeholders(String text) => {
      for (final match in RegExp(r'(?<!\w)\{(\w+)[,}]').allMatches(text))
        match[1]!,
    };

    for (final code in codes) {
      test('$code tem todas as frases, com os mesmos dados', () {
        final arb = read(code);
        expect(keysOf(arb).toSet(), keysOf(portuguese).toSet());
        for (final key in keysOf(arb)) {
          expect(arb[key], isNotEmpty, reason: key);
          expect(
            placeholders(arb[key] as String),
            placeholders(portuguese[key] as String),
            reason: key,
          );
        }
      });
    }

    test('As configurações do Android têm os mesmos idiomas', () {
      final xml = File(
        'android/app/src/main/res/xml/locales_config.xml',
      ).readAsStringSync();
      expect([
        for (final match in RegExp('android:name="(.+?)"').allMatches(xml))
          match[1],
      ], codes);
    });

    test('Cada idioma escreve a data do seu jeito', () async {
      await initializeDateFormatting();
      final date = DateTime(2026, 12, 23);
      String doneOn(String code) =>
          lookupAppLocalizations(Locale(code)).doneOn('X', date);
      expect(doneOn('pt'), 'X em 23/12/2026');
      expect(doneOn('en'), 'X on Dec 23, 2026');
      expect(doneOn('es'), 'X el 23/12/2026');
    });
  });

  group('No app', () {
    setUp(() => LocalStorage.instance.load(inMemory: true));
    tearDown(Hive.close);

    Future<void> open(
      WidgetTester tester,
      Locale phone, [
      FakeAuthRepository? auth,
    ]) async {
      final app = signedInApp(auth);
      tester.platformDispatcher.localesTestValue = [phone];
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
    }

    for (final (phone, title) in const [
      (Locale('es', 'MX'), 'Categorías'),
      (Locale('fr'), 'Categories'),
    ]) {
      testWidgets('Celular em $phone', (tester) async {
        await open(tester, phone);
        expect(find.text(title), findsWidgets);
      });
    }

    testWidgets('Escolhe no Perfil, lembra e volta a seguir o celular', (
      tester,
    ) async {
      final auth = FakeAuthRepository(account: FakeAuthRepository.marina);
      await open(tester, const Locale('pt'), auth);
      expect(auth.language, 'pt');
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Idioma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Idioma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Español'));
      await tester.pumpAndSettle();
      expect(find.text('Cerrar sesión'), findsOneWidget);
      // A conta acompanha, para os e-mails chegarem no mesmo idioma.
      expect(auth.language, 'es');

      // Sair da conta não muda o idioma.
      await SettingsRepository().clearAccountSettings();
      await open(tester, const Locale('pt'));
      expect(find.text('Categorías'), findsWidgets);

      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Idioma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Idioma'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sistema').last);
      await tester.pumpAndSettle();
      expect(find.text('Sair da conta'), findsOneWidget);
      expect(SettingsRepository().locale, isNull);
    });

    for (final locale in AppLocalizations.supportedLocales) {
      for (final (width, scale) in [(320.0, 1.0), (360.0, 1.6)]) {
        testWidgets('Telas em $locale cabem em $width com fonte ${scale}x', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, 700);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          final movies = Category.create(
            name: 'Filmes',
            iconKey: 'movie',
            colorKey: 'purple',
          );
          await CategoryRepository().save(movies);
          await ItemRepository().save(
            Item.create(
              name: 'Duna',
              categoryId: movies.id,
              statusId: ItemStatus.done.id,
            ),
          );
          final l10n = lookupAppLocalizations(locale);
          await open(tester, locale);
          final navigator = tester.state<NavigatorState>(
            find.byType(Navigator).first,
          );

          Future<void> visit(String route, {Object? arguments}) async {
            navigator.pushNamed(route, arguments: arguments);
            await tester.pumpAndSettle();
            navigator.pop();
            await tester.pumpAndSettle();
          }

          await visit(LoginPage.route);
          await visit(SignUpPage.route);
          await visit(CategoryFormPage.route);
          await visit(CollectionFormPage.route);
          await visit(SearchPage.route);
          navigator.pushNamed(TutorialPage.route);
          await tester.pumpAndSettle();
          await tester.tap(find.text(l10n.introStart));
          await tester.pumpAndSettle();
          expect(find.text(l10n.tutorialTapHere), findsOne);
          navigator.pop();
          await tester.pumpAndSettle();
          await visit(HowToUsePage.route);
          for (final tip in AppTip.values) {
            await visit(TipPage.route, arguments: tip);
          }
          await visit(
            ItemFormPage.route,
            arguments: (
              item: null,
              categoryId: movies.id,
              collection: null,
              shared: null,
            ),
          );
          for (final area in [l10n.collections, l10n.profile]) {
            await tester.tap(find.text(area).last);
            await tester.pumpAndSettle();
          }
          await tester.tap(find.text(l10n.categories).last);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Filmes'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Duna'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text(l10n.reviewTitle));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l10n.reviewTitle));
          await tester.pumpAndSettle();
          expect(find.text(l10n.reviewPrompt), findsOneWidget);
        });
      }
    }
  });
}

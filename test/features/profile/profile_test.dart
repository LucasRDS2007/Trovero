import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/storage/settings_repository.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';

import '../../signed_in_app.dart';

void main() {
  setUp(() => LocalStorage.instance.load(inMemory: true));
  tearDown(Hive.close);

  Future<void> openProfile(WidgetTester tester) async {
    // Uma chave nova recria o app inteiro, como fechar e abrir.
    await tester.pumpWidget(signedInApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
  }

  Future<void> chooseTheme(WidgetTester tester, String theme) async {
    await tester.ensureVisible(find.text('Tema'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tema'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(theme).last);
    await tester.pumpAndSettle();
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(AppPageTitle))).brightness;

  testWidgets('Escolhe o tema e lembra ao abrir de novo', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await openProfile(tester);
    expect(brightness(tester), Brightness.light);

    await chooseTheme(tester, 'Escuro');
    expect(brightness(tester), Brightness.dark);

    await openProfile(tester);
    expect(brightness(tester), Brightness.dark);
    expect(SettingsRepository().themeMode, ThemeMode.dark);

    // Em Sistema, volta a acompanhar o aparelho.
    await chooseTheme(tester, 'Sistema');
    expect(brightness(tester), Brightness.light);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.dark);
    expect(SettingsRepository().themeMode, ThemeMode.system);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 2.0),
    (const Size(1024, 1366), 1.0),
  ]) {
    testWidgets('Perfil cabe em $size com fonte ${scale}x', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await openProfile(tester);
      await chooseTheme(tester, 'Escuro');
      expect(find.text('Escuro'), findsOneWidget);
    });
  }
}

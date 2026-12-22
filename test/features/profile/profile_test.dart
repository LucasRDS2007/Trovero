import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/main.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/storage/settings_repository.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';

void main() {
  setUp(() => LocalStorage.instance.load(inMemory: true));
  tearDown(Hive.close);

  Future<void> openProfile(WidgetTester tester) async {
    // Uma chave nova recria o app inteiro, como fechar e abrir.
    await tester.pumpWidget(MainApp(key: UniqueKey()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Entrar'));
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(AppPageTitle))).brightness;

  testWidgets('Escolhe o tema e lembra ao abrir de novo', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await openProfile(tester);
    expect(brightness(tester), Brightness.light);

    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.dark);

    await openProfile(tester);
    expect(brightness(tester), Brightness.dark);
    expect(SettingsRepository().themeMode, ThemeMode.dark);

    // Em Sistema, volta a acompanhar o aparelho.
    await tester.tap(find.text('Sistema'));
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.light);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.dark);
    expect(SettingsRepository().themeMode, ThemeMode.system);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 2.0),
    (const Size(844, 390), 1.0),
    (const Size(1024, 1366), 1.0),
  ]) {
    testWidgets('Perfil cabe em $size com fonte ${scale}x', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await openProfile(tester);
      expect(find.text('Escuro'), findsOneWidget);
    });
  }
}

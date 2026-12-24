import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/auth/models/auth_rules.dart';
import 'package:trovero/features/auth/views/login_page.dart';
import 'package:trovero/features/auth/views/sign_up_page.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/main.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/widgets/app_button.dart';

import '../../l10n_pt.dart';
import '../../fake_auth_repository.dart';
import '../../fake_cloud_repository.dart';
import '../../fake_network_monitor.dart';
import '../../signed_in_app.dart';

void main() {
  late Directory folder;

  setUp(() async {
    await LocalStorage.instance.load(inMemory: true);
    folder = Directory.systemTemp.createTempSync('trovero_auth');
    await ImageStorage.instance.load(folder: folder);
  });
  tearDown(() async {
    await Hive.close();
    folder.deleteSync(recursive: true);
  });

  Future<void> openApp(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    usePortuguese();
    await tester.pumpWidget(
      MainApp(
        authRepository: FakeAuthRepository(),
        cloudRepository: FakeCloudRepository(),
        networkMonitor: FakeNetworkMonitor(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String hint) =>
      find.ancestor(of: find.text(hint), matching: find.byType(TextFormField));

  Future<void> openSignUp(WidgetTester tester) async {
    await tapVisible(tester, find.text('Criar conta'));
    expect(find.byType(SignUpPage), findsOneWidget);
  }

  final signUpButton = find.widgetWithText(AppButton, 'Criar conta');

  testWidgets('Entrar confere os campos e a senha, e não volta ao login', (
    tester,
  ) async {
    await openApp(tester);
    await tapVisible(tester, find.text('Entrar'));
    expect(find.text('Informe seu e-mail.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);

    await tester.enterText(field('voce@email.com'), 'marina@email.com');
    await tester.enterText(field('Sua senha'), 'errada');
    await tapVisible(tester, find.text('Entrar'));
    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);

    await tester.enterText(
      find.byType(TextFormField).last,
      FakeAuthRepository.validPassword,
    );
    await tapVisible(tester, find.text('Entrar'));

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(LoginPage, skipOffstage: false), findsNothing);
  });

  testWidgets('Perfil mostra a conta e sair volta para o login', (
    tester,
  ) async {
    final auth = FakeAuthRepository(account: FakeAuthRepository.marina);
    await tester.pumpWidget(signedInApp(auth));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Perfil').last);
    expect(find.text('Marina'), findsOneWidget);
    expect(find.text('marina@email.com'), findsOneWidget);

    await tapVisible(tester, find.text('Sair da conta'));
    await tapVisible(tester, find.text('Sair'));
    expect(auth.account, isNull);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(HomePage, skipOffstage: false), findsNothing);
  });

  testWidgets('Criar conta abre e a seta volta para o login', (tester) async {
    await openApp(tester);
    await openSignUp(tester);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    expect(find.byType(SignUpPage), findsNothing);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('Criar conta mostra os erros e só entra com dados válidos', (
    tester,
  ) async {
    await openApp(tester);
    await openSignUp(tester);
    await tapVisible(tester, signUpButton);

    expect(find.text('Informe seu nome.'), findsOneWidget);
    expect(find.text('Informe seu e-mail.'), findsOneWidget);
    expect(find.text('Use pelo menos 8 caracteres.'), findsOneWidget);

    await tester.enterText(field('Como quer ser chamado'), 'Marina');
    await tester.enterText(field('voce@email.com'), 'marina@email.com');
    await tester.enterText(field('Pelo menos 8 caracteres'), '12345678');
    await tester.pumpAndSettle();
    expect(find.text('Informe seu nome.'), findsNothing);

    await tapVisible(tester, signUpButton);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Google e senha esquecida avisam que ainda não existem', (
    tester,
  ) async {
    await openApp(tester);
    for (final label in ['Continuar com Google', 'Esqueci minha senha']) {
      await tapVisible(tester, find.text(label));
      expect(find.text('Disponível em breve.'), findsOneWidget);
      ScaffoldMessenger.of(
        tester.element(find.byType(LoginPage)),
      ).removeCurrentSnackBar();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('O rótulo do campo é lido por leitores de tela', (tester) async {
    final semantics = tester.ensureSemantics();
    await openApp(tester);
    final node = tester.getSemantics(field('voce@email.com'));
    expect(node.label, contains('E-mail'));
    expect(node.flagsCollection.isTextField, isTrue);
    semantics.dispose();
  });

  testWidgets('Cabe em celular pequeno com fonte grande', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openApp(tester, size: const Size(320, 568));
    await openSignUp(tester);
    // Um estouro de layout faz o teste falhar sozinho.
  });

  test('Regras dos dados de conta', () {
    expect(AuthRules.name(l10nPt, '   '), isNotNull);
    expect(AuthRules.name(l10nPt, 'Marina'), isNull);
    expect(AuthRules.email(l10nPt, 'marina@'), isNotNull);
    expect(AuthRules.email(l10nPt, ' marina@email.com '), isNull);
    expect(AuthRules.newPassword(l10nPt, '1234567'), isNotNull);
    expect(AuthRules.newPassword(l10nPt, '12345678'), isNull);
  });
}

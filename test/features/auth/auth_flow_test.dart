import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trovero/features/tutorial/views/tutorial_page.dart';
import 'package:trovero/features/auth/models/auth_rules.dart';
import 'package:trovero/features/auth/views/login_page.dart';
import 'package:trovero/features/auth/views/sign_up_page.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/main.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/storage/settings_repository.dart';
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
    // Com a conta vazia, o tutorial abriria por cima da Home.
    await SettingsRepository().saveTutorialSeen();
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
    FakeAuthRepository? auth,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    usePortuguese();
    await tester.pumpWidget(
      MainApp(
        authRepository: auth ?? FakeAuthRepository(),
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

  testWidgets('Entra com o Google e, com a conta vazia, vê o tutorial', (
    tester,
  ) async {
    await SettingsRepository().clearAccountSettings();
    await openApp(tester);
    await tapVisible(tester, find.text('Continuar com Google'));
    expect(find.byType(TutorialPage), findsOneWidget);
    await tester.tap(find.text('Pular'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  group('Confirmar o e-mail', () {
    late FakeAuthRepository auth;
    setUp(() => auth = FakeAuthRepository()..needsConfirmation = true);

    Future<void> confirm(WidgetTester tester, String code) async {
      await tester.enterText(field('O que chegou no e-mail'), code);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Confirmar código'));
    }

    testWidgets('quem cria a conta entra com o código', (tester) async {
      await openApp(tester, auth: auth);
      await openSignUp(tester);
      await tester.enterText(field('Como quer ser chamado'), 'Marina');
      await tester.enterText(field('voce@email.com'), 'marina@email.com');
      await tester.enterText(field('Pelo menos 8 caracteres'), 'nova-senha');
      await tester.pumpAndSettle();
      await tapVisible(tester, signUpButton);
      // O código já foi ao criar a conta.
      expect(auth.codesSentTo, isEmpty);

      await confirm(tester, '999999');
      expect(find.byType(HomePage), findsNothing);
      await confirm(tester, FakeAuthRepository.validCode);
      expect(find.byType(HomePage), findsOneWidget);
      expect(auth.newPassword, 'nova-senha');
    });

    testWidgets('quem parou no meio recebe outro código ao entrar', (
      tester,
    ) async {
      await openApp(tester, auth: auth);
      await tester.enterText(field('voce@email.com'), 'marina@email.com');
      await tester.enterText(
        field('Sua senha'),
        FakeAuthRepository.validPassword,
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Entrar'));
      expect(auth.codesSentTo, ['marina@email.com']);
      await confirm(tester, FakeAuthRepository.validCode);
      expect(find.byType(HomePage), findsOneWidget);
    });
  });

  group('Recuperar a senha', () {
    late FakeAuthRepository auth;

    Future<void> askCode(WidgetTester tester, {Size? size}) async {
      auth = FakeAuthRepository();
      await openApp(tester, auth: auth, size: size ?? const Size(390, 844));
      await tester.enterText(field('voce@email.com'), 'marina@email.com');
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Esqueci minha senha'));
      // O e-mail já digitado vem junto.
      await tapVisible(tester, find.text('Enviar código'));
      expect(auth.codesSentTo, ['marina@email.com']);
    }

    Future<void> confirm(WidgetTester tester, String code) async {
      await tester.enterText(field('O que chegou no e-mail'), code);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Confirmar código'));
    }

    Future<void> save(WidgetTester tester, String password) async {
      await tester.enterText(field('Pelo menos 8 caracteres'), password);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Salvar senha nova'));
    }

    testWidgets('com o código, troca a senha e entra', (tester) async {
      await askCode(tester);
      await confirm(tester, '');
      expect(find.text('Digite só os números do código.'), findsOneWidget);
      await confirm(tester, '999999');
      expect(
        find.text('Código errado ou vencido. Confira ou peça outro.'),
        findsOneWidget,
      );
      expect(field('Pelo menos 8 caracteres'), findsNothing);

      await confirm(tester, FakeAuthRepository.validCode);
      // O código sozinho não entra no app.
      expect(find.byType(HomePage), findsNothing);
      await save(tester, 'nova-senha');
      expect(auth.newPassword, 'nova-senha');
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('desistir da senha nova não deixa dentro da conta', (
      tester,
    ) async {
      await askCode(tester);
      await confirm(tester, FakeAuthRepository.validCode);
      await save(tester, FakeAuthRepository.validPassword);
      expect(
        find.text('A senha nova precisa ser diferente da atual.'),
        findsOneWidget,
      );

      await tapVisible(tester, find.byTooltip('Voltar'));
      expect(auth.account, isNull);
      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('pede outro código depois da espera, ou muda o e-mail', (
      tester,
    ) async {
      await askCode(tester);
      await tapVisible(tester, find.textContaining('Enviar outro código em'));
      expect(auth.codesSentTo, hasLength(1));
      for (var i = 0; i < 61; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await tapVisible(tester, find.text('Enviar outro código'));
      expect(auth.codesSentTo, hasLength(2));

      await tapVisible(tester, find.text('Usar outro e-mail'));
      expect(find.text('Enviar código'), findsOneWidget);
    });

    testWidgets('cabe em celular pequeno com fonte grande', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await askCode(tester, size: const Size(320, 568));
      await confirm(tester, FakeAuthRepository.validCode);
      expect(find.text('Salvar senha nova'), findsOneWidget);
    });
  });

  testWidgets('O olho mostra e esconde a senha', (tester) async {
    await openApp(tester);
    final password = find.byWidgetPredicate(
      (widget) => widget is EditableText && widget.obscureText,
    );
    expect(password, findsOneWidget);
    await tapVisible(tester, find.byTooltip('Mostrar senha'));
    expect(password, findsNothing);
    await tapVisible(tester, find.byTooltip('Ocultar senha'));
    expect(password, findsOneWidget);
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

import 'dart:async';

import 'package:trovero/features/auth/controllers/auth_code_controller.dart';

/// As etapas de recuperar a senha.
enum RecoverStep { email, code, password }

/// Recuperar a senha: pedir o código por e-mail, digitá-lo e criar a senha nova.
/// No fim, a pessoa já está na conta.
class RecoverPasswordController extends AuthCodeController {
  RecoverPasswordController(super.repository, {String email = ''}) {
    this.email.text = email;
  }

  RecoverStep _step = RecoverStep.email;
  bool _isDone = false;

  RecoverStep get step => _step;

  /// O código já abre a conta, mas ainda falta a senha nova.
  @override
  bool get hasEntered => _isDone && super.hasEntered;

  @override
  Future<void> send() => switch (_step) {
    RecoverStep.email => sendCode(),
    RecoverStep.code => _verifyCode(),
    RecoverStep.password => _savePassword(),
  };

  /// Volta à primeira etapa, para corrigir o e-mail.
  void changeEmail() {
    clearResendDelay();
    _step = RecoverStep.email;
    code.clear();
    startStep();
  }

  @override
  Future<void> sendCode() async {
    await repository.sendRecoveryCode(email.text.trim());
    if (isDisposed) return;
    if (_step == RecoverStep.email) {
      _step = RecoverStep.code;
      startStep();
    }
    startResendDelay();
  }

  Future<void> _verifyCode() async {
    await repository.verifyRecoveryCode(
      email: email.text.trim(),
      code: code.text.trim(),
    );
    // Quem saiu da tela durante a espera não fica na conta.
    if (isDisposed) return repository.signOut();
    clearResendDelay();
    _step = RecoverStep.password;
    startStep();
  }

  Future<void> _savePassword() async {
    await repository.changePassword(password.text);
    _isDone = true;
  }

  @override
  void dispose() {
    // O código já abre a conta: quem desiste antes da senha nova não fica nela.
    if (_step == RecoverStep.password && !_isDone) {
      unawaited(repository.signOut());
    }
    super.dispose();
  }
}

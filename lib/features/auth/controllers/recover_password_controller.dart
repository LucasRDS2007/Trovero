import 'dart:async';

import 'package:flutter/material.dart';
import 'package:trovero/features/auth/controllers/auth_form_controller.dart';

/// As etapas de recuperar a senha.
enum RecoverStep { email, code, password }

/// Recuperar a senha: pedir o código por e-mail, digitá-lo e criar a senha nova.
/// No fim, a pessoa já está na conta.
class RecoverPasswordController extends AuthFormController {
  RecoverPasswordController(super.repository, {String email = ''}) {
    this.email.text = email;
  }

  /// O Supabase recusa um pedido antes disso.
  static const int resendDelay = 60;

  final TextEditingController code = TextEditingController();

  RecoverStep _step = RecoverStep.email;
  bool _isDone = false;
  int _secondsToResend = 0;
  Timer? _timer;

  RecoverStep get step => _step;

  /// Quanto falta para poder pedir outro código.
  int get secondsToResend => _secondsToResend;

  /// O código já abre a conta, mas ainda falta a senha nova.
  @override
  bool get hasEntered => _isDone && super.hasEntered;

  @override
  Future<void> send() => switch (_step) {
    RecoverStep.email => _sendCode(),
    RecoverStep.code => _verifyCode(),
    RecoverStep.password => _savePassword(),
  };

  Future<void> resendCode() async {
    if (_secondsToResend == 0) await run(_sendCode);
  }

  /// Volta à primeira etapa, para corrigir o e-mail.
  void changeEmail() {
    _timer?.cancel();
    _secondsToResend = 0;
    _step = RecoverStep.email;
    code.clear();
    startStep();
  }

  Future<void> _sendCode() async {
    await repository.sendRecoveryCode(email.text.trim());
    if (isDisposed) return;
    if (_step == RecoverStep.email) {
      _step = RecoverStep.code;
      startStep();
    }
    _secondsToResend = resendDelay;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsToResend--;
      if (_secondsToResend == 0) timer.cancel();
      notifyListeners();
    });
  }

  Future<void> _verifyCode() async {
    await repository.verifyRecoveryCode(
      email: email.text.trim(),
      code: code.text.trim(),
    );
    // Quem saiu da tela durante a espera não fica na conta.
    if (isDisposed) return repository.signOut();
    _timer?.cancel();
    _step = RecoverStep.password;
    startStep();
  }

  Future<void> _savePassword() async {
    await repository.changePassword(password.text);
    _isDone = true;
  }

  @override
  void dispose() {
    _timer?.cancel();
    code.dispose();
    // O código já abre a conta: quem desiste antes da senha nova não fica nela.
    if (_step == RecoverStep.password && !_isDone) {
      unawaited(repository.signOut());
    }
    super.dispose();
  }
}

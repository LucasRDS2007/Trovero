import 'dart:async';

import 'package:trovero/features/auth/controllers/auth_code_controller.dart';
import 'package:trovero/features/auth/models/auth_failure.dart';

/// Confirmar, com um código, que o e-mail da conta é mesmo da pessoa.
class ConfirmEmailController extends AuthCodeController {
  /// [newPassword] vem de quem acabou de criar a conta, e o código já foi enviado.
  /// Sem ela, a pessoa tentou entrar, e um código novo é pedido.
  ConfirmEmailController(
    super.repository, {
    required String email,
    this.newPassword,
  }) {
    this.email.text = email;
    if (newPassword != null) {
      startResendDelay();
    } else {
      unawaited(run(_sendFirstCode));
    }
  }

  final String? newPassword;

  @override
  Future<void> send() async {
    final email = this.email.text.trim();
    await repository.verifyEmailCode(email: email, code: code.text.trim());
    // Quem saiu da tela durante a espera não fica na conta.
    if (isDisposed) return repository.signOut();
    await _keepNewPassword();
  }

  @override
  Future<void> sendCode() async {
    await repository.resendEmailCode(email.text.trim());
    if (!isDisposed) startResendDelay();
  }

  Future<void> _sendFirstCode() async {
    try {
      await sendCode();
    } on AuthFailure catch (failure) {
      // Um código acabou de ser enviado, e ainda vale.
      if (failure != AuthFailure.tooManyAttempts) rethrow;
      if (!isDisposed) startResendDelay();
    }
  }

  /// Se a conta já tinha sido criada antes e não confirmada, o Supabase mantém a
  /// senha antiga, talvez de outra pessoa. Vale a que foi digitada agora.
  Future<void> _keepNewPassword() async {
    final newPassword = this.newPassword;
    if (newPassword == null) return;
    try {
      await repository.changePassword(newPassword);
    } on AuthFailure {
      // Quase sempre é a mesma senha. O código já valeu, então a pessoa entra.
    }
  }
}

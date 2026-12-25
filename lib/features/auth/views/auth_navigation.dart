import 'package:flutter/widgets.dart';
import 'package:trovero/features/auth/controllers/auth_form_controller.dart';
import 'package:trovero/features/auth/models/auth_failure.dart';
import 'package:trovero/features/auth/views/confirm_email_page.dart';
import 'package:trovero/features/home/views/home_page.dart';

/// O caminho comum das telas da conta.
class AuthNavigation {
  const AuthNavigation._();

  /// Envia o formulário. Quem entrou vai para o app, e quem ainda não confirmou o
  /// e-mail, para a tela do código. [newPassword] é a de uma conta recém-criada.
  static Future<void> submit(
    BuildContext context,
    AuthFormController controller, {
    String? newPassword,
  }) async {
    final hasEntered = await controller.submit();
    if (!context.mounted) return;
    if (hasEntered) {
      _enter(context);
    } else if (controller.error == AuthFailure.emailNotConfirmed) {
      Navigator.pushNamed(
        context,
        ConfirmEmailPage.route,
        arguments: (
          email: controller.email.text.trim(),
          newPassword: newPassword,
        ),
      );
    }
  }

  static Future<void> signInWithGoogle(
    BuildContext context,
    AuthFormController controller,
  ) async {
    final hasEntered = await controller.signInWithGoogle();
    if (hasEntered && context.mounted) _enter(context);
  }

  static void _enter(BuildContext context) =>
      Navigator.pushNamedAndRemoveUntil(context, HomePage.route, (_) => false);
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/controllers/confirm_email_controller.dart';
import 'package:trovero/features/auth/views/auth_navigation.dart';
import 'package:trovero/features/auth/views/widgets/auth_code_step.dart';
import 'package:trovero/features/auth/views/widgets/auth_form_layout.dart';
import 'package:trovero/l10n/l10n.dart';

/// A conta que falta confirmar. A senha só vem quando ela acabou de ser criada.
typedef EmailToConfirm = ({String email, String? newPassword});

/// Tela de confirmar o e-mail da conta com um código.
class ConfirmEmailPage extends StatelessWidget {
  const ConfirmEmailPage({super.key});

  /// Recebe um [EmailToConfirm] em `arguments`.
  static const String route = '/confirm-email';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ConfirmEmailController>();

    return AuthFormLayout(
      controller: controller,
      title: context.l10n.confirmEmailTitle,
      subtitle: context.l10n.codeTagline,
      child: AuthCodeStep(
        controller: controller,
        note: context.l10n.confirmEmailNote(controller.email.text),
        onSubmit: () => AuthNavigation.submit(context, controller),
        onChangeEmail: () => Navigator.pop(context),
      ),
    );
  }
}

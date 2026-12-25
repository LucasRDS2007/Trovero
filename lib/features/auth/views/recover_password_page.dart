import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/controllers/recover_password_controller.dart';
import 'package:trovero/features/auth/models/auth_rules.dart';
import 'package:trovero/features/auth/views/auth_navigation.dart';
import 'package:trovero/features/auth/views/widgets/auth_code_step.dart';
import 'package:trovero/features/auth/views/widgets/auth_form_layout.dart';
import 'package:trovero/features/auth/views/widgets/auth_submit_button.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Tela de recuperar a senha.
class RecoverPasswordPage extends StatelessWidget {
  const RecoverPasswordPage({super.key});

  /// Recebe em `arguments` o e-mail já digitado na tela de entrar.
  static const String route = '/recover-password';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecoverPasswordController>();
    final l10n = context.l10n;

    return AuthFormLayout(
      controller: controller,
      title: l10n.recoverTitle,
      subtitle: switch (controller.step) {
        RecoverStep.email => l10n.recoverEmailTagline,
        RecoverStep.code => l10n.codeTagline,
        RecoverStep.password => l10n.recoverPasswordTagline,
      },
      // Cada etapa tem os próprios campos.
      child: KeyedSubtree(
        key: ValueKey(controller.step),
        child: switch (controller.step) {
          RecoverStep.email => _emailStep(context, controller),
          RecoverStep.code => AuthCodeStep(
            controller: controller,
            note: l10n.recoverCodeNote(controller.email.text.trim()),
            onSubmit: () => AuthNavigation.submit(context, controller),
            onChangeEmail: controller.changeEmail,
          ),
          RecoverStep.password => _passwordStep(context, controller),
        },
      ),
    );
  }

  Widget _emailStep(
    BuildContext context,
    RecoverPasswordController controller,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSizes.xxl,
    children: [
      AppTextField(
        label: context.l10n.emailLabel,
        hint: context.l10n.emailHint,
        controller: controller.email,
        validator: (value) => AuthRules.email(context.l10n, value),
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => AuthNavigation.submit(context, controller),
      ),
      AuthSubmitButton(
        controller: controller,
        label: context.l10n.recoverSendCode,
        busyLabel: context.l10n.recoverSendingCode,
        onPressed: () => AuthNavigation.submit(context, controller),
      ),
    ],
  );

  Widget _passwordStep(
    BuildContext context,
    RecoverPasswordController controller,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSizes.xxl,
    children: [
      AppTextField(
        label: context.l10n.newPasswordLabel,
        hint: context.l10n.newPasswordHint(AuthRules.minPasswordLength),
        controller: controller.password,
        validator: (value) => AuthRules.newPassword(context.l10n, value),
        obscureText: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => AuthNavigation.submit(context, controller),
      ),
      AuthSubmitButton(
        controller: controller,
        label: context.l10n.recoverSave,
        busyLabel: context.l10n.recoverSaving,
        onPressed: () => AuthNavigation.submit(context, controller),
      ),
    ],
  );
}

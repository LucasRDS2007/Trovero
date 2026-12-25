import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/controllers/recover_password_controller.dart';
import 'package:trovero/features/auth/models/auth_rules.dart';
import 'package:trovero/features/auth/views/widgets/auth_submit_button.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_header.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Tela de recuperar a senha.
class RecoverPasswordPage extends StatelessWidget {
  const RecoverPasswordPage({super.key});

  /// Recebe em `arguments` o e-mail já digitado na tela de entrar.
  static const String route = '/recover-password';

  Future<void> _submit(BuildContext context) async {
    final hasEntered = await context.read<RecoverPasswordController>().submit();
    if (!hasEntered || !context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, HomePage.route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RecoverPasswordController>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              AppHeader(
                title: context.l10n.recoverTitle,
                subtitle: switch (controller.step) {
                  RecoverStep.email => context.l10n.recoverEmailTagline,
                  RecoverStep.code => context.l10n.recoverCodeTagline,
                  RecoverStep.password => context.l10n.recoverPasswordTagline,
                },
              ),
              Container(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                padding: EdgeInsets.fromLTRB(
                  AppSizes.page,
                  AppSizes.xxl,
                  AppSizes.page,
                  AppSizes.page + MediaQuery.viewPaddingOf(context).bottom,
                ),
                child: Form(
                  key: controller.formKey,
                  autovalidateMode: controller.autovalidateMode,
                  child: Column(
                    // Cada etapa tem os próprios campos.
                    key: ValueKey(controller.step),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: switch (controller.step) {
                      RecoverStep.email => _emailStep(context, controller),
                      RecoverStep.code => _codeStep(context, controller),
                      RecoverStep.password => _passwordStep(
                        context,
                        controller,
                      ),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _emailStep(
    BuildContext context,
    RecoverPasswordController controller,
  ) => [
    AppTextField(
      label: context.l10n.emailLabel,
      hint: context.l10n.emailHint,
      controller: controller.email,
      validator: (value) => AuthRules.email(context.l10n, value),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(context),
    ),
    const SizedBox(height: AppSizes.xxl),
    AuthSubmitButton(
      controller: controller,
      label: context.l10n.recoverSendCode,
      busyLabel: context.l10n.recoverSendingCode,
      onPressed: () => _submit(context),
    ),
  ];

  List<Widget> _codeStep(
    BuildContext context,
    RecoverPasswordController controller,
  ) {
    final seconds = controller.secondsToResend;

    return [
      Text(
        context.l10n.recoverCodeNote(controller.email.text.trim()),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: AppSizes.xl),
      AppTextField(
        label: context.l10n.recoverCodeLabel,
        hint: context.l10n.recoverCodeHint,
        controller: controller.code,
        validator: (value) => AuthRules.code(context.l10n, value),
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(context),
      ),
      const SizedBox(height: AppSizes.xxl),
      AuthSubmitButton(
        controller: controller,
        label: context.l10n.recoverConfirmCode,
        busyLabel: context.l10n.recoverConfirmingCode,
        onPressed: () => _submit(context),
      ),
      const SizedBox(height: AppSizes.md),
      TextButton(
        onPressed: seconds > 0 || controller.isBusy
            ? null
            : controller.resendCode,
        child: Text(
          seconds > 0
              ? context.l10n.recoverResendIn(seconds)
              : context.l10n.recoverResend,
        ),
      ),
      TextButton(
        onPressed: controller.isBusy ? null : controller.changeEmail,
        child: Text(context.l10n.recoverChangeEmail),
      ),
    ];
  }

  List<Widget> _passwordStep(
    BuildContext context,
    RecoverPasswordController controller,
  ) => [
    AppTextField(
      label: context.l10n.newPasswordLabel,
      hint: context.l10n.newPasswordHint(AuthRules.minPasswordLength),
      controller: controller.password,
      validator: (value) => AuthRules.newPassword(context.l10n, value),
      obscureText: true,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(context),
    ),
    const SizedBox(height: AppSizes.xxl),
    AuthSubmitButton(
      controller: controller,
      label: context.l10n.recoverSave,
      busyLabel: context.l10n.recoverSaving,
      onPressed: () => _submit(context),
    ),
  ];
}

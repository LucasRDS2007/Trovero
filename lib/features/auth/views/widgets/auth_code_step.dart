import 'package:flutter/material.dart';
import 'package:trovero/features/auth/controllers/auth_code_controller.dart';
import 'package:trovero/features/auth/models/auth_rules.dart';
import 'package:trovero/features/auth/views/widgets/auth_submit_button.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Digitar o código que chegou por e-mail, pedir outro ou mudar o e-mail.
class AuthCodeStep extends StatelessWidget {
  const AuthCodeStep({
    super.key,
    required this.controller,
    required this.note,
    required this.onSubmit,
    required this.onChangeEmail,
  });

  final AuthCodeController controller;

  /// Para onde o código foi.
  final String note;
  final VoidCallback onSubmit;
  final VoidCallback onChangeEmail;

  @override
  Widget build(BuildContext context) {
    final seconds = controller.secondsToResend;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(note, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: AppSizes.xl),
        AppTextField(
          label: context.l10n.codeLabel,
          hint: context.l10n.codeHint,
          controller: controller.code,
          validator: (value) => AuthRules.code(context.l10n, value),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onSubmit(),
        ),
        const SizedBox(height: AppSizes.xxl),
        AuthSubmitButton(
          controller: controller,
          label: context.l10n.codeConfirm,
          busyLabel: context.l10n.codeConfirming,
          onPressed: onSubmit,
        ),
        const SizedBox(height: AppSizes.md),
        TextButton(
          onPressed: seconds > 0 || controller.isBusy
              ? null
              : controller.resendCode,
          child: Text(
            seconds > 0
                ? context.l10n.codeResendIn(seconds)
                : context.l10n.codeResend,
          ),
        ),
        TextButton(
          onPressed: controller.isBusy ? null : onChangeEmail,
          child: Text(context.l10n.codeChangeEmail),
        ),
      ],
    );
  }
}

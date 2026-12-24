import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:trovero/features/auth/controllers/auth_form_controller.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';

/// Botão de entrar ou criar conta, com o erro da última tentativa em cima.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.controller,
    required this.label,
    required this.busyLabel,
    required this.onPressed,
  });

  final AuthFormController controller;
  final String label;

  /// Durante a espera.
  final String busyLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final error = controller.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.md,
      children: [
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error.messageIn(context.l10n),
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: AppColors.of(context).error,
              ),
            ),
          ),
        AppButton(
          label: controller.isBusy ? busyLabel : label,
          onPressed: controller.isBusy ? null : onPressed,
        ),
      ],
    );
  }
}

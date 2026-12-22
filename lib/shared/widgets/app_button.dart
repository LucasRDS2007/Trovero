import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Botão em pílula. Preenchido por padrão; use [outlined] na ação secundária.
///
/// ```dart
/// AppButton(label: 'Entrar', onPressed: _signIn);
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.destructive = false,
  });

  final String label;

  /// `null` desabilita o botão.
  final VoidCallback? onPressed;

  final bool outlined;

  /// Vermelho, para ações que apagam algo.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final (background, foreground) = switch (this) {
      AppButton(destructive: true) => (colors.error, colors.onError),
      AppButton(outlined: true) => (colors.surface, colors.textPrimary),
      _ => (colors.primary, colors.onPrimary),
    };

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        textStyle: Theme.of(context).textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.page),
        minimumSize: Size.fromHeight(
          outlined ? AppSizes.outlinedButtonHeight : AppSizes.buttonHeight,
        ),
        shape: const StadiumBorder(),
        side: outlined
            ? BorderSide(color: colors.border, width: AppSizes.borderWidth)
            : null,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

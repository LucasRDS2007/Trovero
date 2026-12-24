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
    this.color,
    this.onColor,
  });

  final String label;

  /// `null` desabilita o botão.
  final VoidCallback? onPressed;

  final bool outlined;

  /// Vermelho, para ações que apagam algo.
  final bool destructive;

  /// Fundo e texto, sobre um fundo colorido. Sem eles, são os do tema.
  final Color? color;
  final Color? onColor;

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
        backgroundColor: color ?? background,
        foregroundColor: onColor ?? foreground,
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

import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Botão só com ícone. O [tooltip] é lido por leitores de tela.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.background,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;

  /// Círculo atrás do ícone, para botões sobre fotos.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 26),
      color: color ?? AppColors.of(context).textPrimary,
      style: IconButton.styleFrom(backgroundColor: background),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(
        width: AppSizes.touchTarget,
        height: AppSizes.touchTarget,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Botão flutuante de adicionar, acima da barra de baixo.
///
/// Use dentro de uma `Stack` que ocupa a tela toda.
class AppFloatingButton extends StatelessWidget {
  const AppFloatingButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  static const double _height = 56;

  /// Espaço que o conteúdo rolável deve deixar no fim para não ficar coberto
  /// pelo botão e pela barra de baixo.
  static double clearanceOf(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom + _height + AppSizes.lg;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Positioned(
      right: AppSizes.lg,
      bottom: MediaQuery.paddingOf(context).bottom + AppSizes.lg,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size(0, _height),
          padding: const EdgeInsets.fromLTRB(18, 0, AppSizes.page, 0),
          shape: const StadiumBorder(),
          textStyle: Theme.of(
            context,
          ).textTheme.labelMedium!.copyWith(fontWeight: FontWeight.w600),
        ),
        icon: const Icon(LucideIcons.plus, size: 23),
        label: Text(label),
      ),
    );
  }
}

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

  /// Aviso com uma ação, no lugar exato do botão, que volta quando ele some.
  static SnackBar notice({
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
  }) => SnackBar(
    duration: const Duration(seconds: 4),
    persist: false,
    margin: const EdgeInsets.fromLTRB(AppSizes.lg, 0, AppSizes.lg, AppSizes.lg),
    padding: const EdgeInsets.only(left: AppSizes.xl),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(_height / 2)),
    ),
    content: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _height),
      child: Align(
        alignment: Alignment.centerLeft,
        heightFactor: 1,
        child: Text(message, maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
    ),
    action: SnackBarAction(label: actionLabel, onPressed: onAction),
  );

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

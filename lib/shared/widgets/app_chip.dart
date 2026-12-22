import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';

/// Botão em pílula com ícone, para escolhas e filtros.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isSelected,
    this.color,
    this.isPlain = false,
  });

  final String label;

  /// Recebe a cor e o tamanho a usar.
  final Widget Function(Color color, double size) icon;
  final VoidCallback onTap;

  /// `null` se for só uma ação, e não uma escolha.
  final bool? isSelected;

  /// Cor da categoria. Sem ela, usa as cores do app.
  final CategoryColor? color;

  /// Sem fundo, para ações secundárias.
  final bool isPlain;

  ({Color background, Color foreground}) _colors(BuildContext context) {
    final colors = AppColors.of(context);
    final color = this.color;
    if (isPlain) {
      return (background: Colors.transparent, foreground: colors.primary);
    }
    if (isSelected ?? false) {
      return color == null
          ? (background: colors.primary, foreground: colors.onPrimary)
          : (background: color.base, foreground: color.ink);
    }
    return color?.chip(context) ??
        (background: colors.surface, foreground: colors.textPrimary);
  }

  @override
  Widget build(BuildContext context) {
    final (:background, :foreground) = _colors(context);

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      child: Material(
        color: background,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            padding: const EdgeInsets.only(left: 13, right: 17),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 7,
              children: [
                icon(foreground, 20),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

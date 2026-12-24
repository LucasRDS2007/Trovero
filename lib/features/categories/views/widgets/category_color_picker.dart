import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';

/// Grade para escolher a cor da categoria.
class CategoryColorPicker extends StatelessWidget {
  const CategoryColorPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final CategoryColor selected;
  final ValueChanged<CategoryColor> onSelected;

  static const double _swatchSize = 50;

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.xs,
      children: [
        Row(
          spacing: AppSizes.md,
          children: [
            Text(
              context.l10n.categoryColor,
              style: texts.titleSmall!.copyWith(fontWeight: FontWeight.w600),
            ),
            Expanded(
              child: Text(
                selected.labelIn(context.l10n),
                textAlign: TextAlign.end,
                style: texts.titleSmall!.copyWith(
                  color: AppColors.of(context).textSecondary,
                ),
              ),
            ),
          ],
        ),
        GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            mainAxisExtent: 56,
          ),
          children: [
            for (final color in CategoryColor.values) _option(context, color),
          ],
        ),
      ],
    );
  }

  Widget _option(BuildContext context, CategoryColor color) {
    final isSelected = color == selected;
    final ring = AppColors.of(context).primary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: color.labelIn(context.l10n),
      child: InkResponse(
        onTap: () => onSelected(color),
        radius: _swatchSize / 2,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: _swatchSize,
            height: _swatchSize,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? ring : ring.withValues(alpha: 0),
                width: 3,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color.base,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

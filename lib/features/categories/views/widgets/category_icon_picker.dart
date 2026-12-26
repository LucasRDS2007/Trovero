import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_icon.dart';

/// Grade para escolher o ícone da categoria.
class CategoryIconPicker extends StatelessWidget {
  const CategoryIconPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final CategoryIcon selected;
  final ValueChanged<CategoryIcon> onSelected;

  static const double _gap = 8;
  static const double _height = 51;

  /// Seis colunas, ou quatro se os botões ficariam pequenos demais para tocar.
  static int _columnsFor(double width) =>
      width >= 6 * AppSizes.touchTarget + 5 * _gap ? 6 : 4;

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.sm,
      children: [
        Text(
          context.l10n.categoryIcon,
          style: texts.titleSmall!.copyWith(fontWeight: FontWeight.w600),
        ),
        LayoutBuilder(
          builder: (context, constraints) => GridView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _columnsFor(constraints.maxWidth),
              mainAxisSpacing: _gap,
              crossAxisSpacing: _gap,
              mainAxisExtent: _height,
            ),
            children: [
              for (final icon in CategoryIcon.choicesFor(selected))
                _option(context, icon),
            ],
          ),
        ),
      ],
    );
  }

  Widget _option(BuildContext context, CategoryIcon icon) {
    final colors = AppColors.of(context);
    final isSelected = icon == selected;

    return Semantics(
      button: true,
      selected: isSelected,
      label: icon.labelIn(context.l10n),
      child: Material(
        color: isSelected ? colors.primary : colors.surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(icon),
          child: Icon(
            icon.data,
            size: 25,
            color: isSelected ? colors.onPrimary : colors.textPrimary,
          ),
        ),
      ),
    );
  }
}

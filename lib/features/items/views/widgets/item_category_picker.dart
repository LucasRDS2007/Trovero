import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_chip.dart';

/// Escolha da categoria do item, com atalho para criar uma nova.
class ItemCategoryPicker extends StatelessWidget {
  const ItemCategoryPicker({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    required this.onCreate,
    this.withoutCategoryLabel,
    this.error,
  });

  final List<Category> categories;
  final String? selectedId;

  /// Recebe `null` se a pessoa escolher ficar sem categoria.
  final ValueChanged<String?> onSelected;
  final VoidCallback onCreate;

  /// Texto da opção de ficar sem categoria. Sem ele, ela não aparece.
  final String? withoutCategoryLabel;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.sm,
      children: [
        Text(
          context.l10n.category,
          style: texts.titleSmall!.copyWith(fontWeight: FontWeight.w600),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (withoutCategoryLabel case final label?)
              AppChip(
                label: label,
                icon: (color, size) =>
                    Icon(LucideIcons.layers, color: color, size: size),
                isSelected: selectedId == null,
                onTap: () => onSelected(null),
              ),
            for (final category in categories)
              AppChip(
                label: category.name,
                icon: (color, size) => Icon(
                  CategoryIcon.fromKey(category.iconKey).data,
                  color: color,
                  size: size,
                ),
                color: CategoryColor.fromKey(category.colorKey),
                isSelected: category.id == selectedId,
                onTap: () => onSelected(category.id),
              ),
            AppChip(
              label: context.l10n.newCategoryShort,
              icon: (color, size) =>
                  Icon(LucideIcons.plus, color: color, size: size),
              isPlain: true,
              onTap: onCreate,
            ),
          ],
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: texts.bodySmall!.copyWith(
                color: AppColors.of(context).error,
              ),
            ),
          ),
      ],
    );
  }
}

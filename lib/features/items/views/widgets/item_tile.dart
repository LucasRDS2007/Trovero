import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/widgets/item_status_area.dart';
import 'package:trovero/features/items/views/widgets/item_status_button.dart';
import 'package:trovero/features/items/views/widgets/item_wanted_mark.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// Linha de um item em listas que misturam categorias. O status muda ali mesmo,
/// menos em listas de escolha.
class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    required this.category,
    required this.onTap,
    this.isSelected,
  });

  final Item item;

  /// `null` em item que está só em uma coleção.
  final Category? category;
  final VoidCallback onTap;

  /// Em listas de escolha, mostra a marcação no lugar do status.
  final bool? isSelected;

  static const double _minHeight = 78;
  static const double avatarSize = 50;

  @override
  Widget build(BuildContext context) {
    if (isSelected != null) return _tile(context);
    return ItemStatusArea(
      item: item,
      statusNames: category?.statusNames,
      // Embaixo da área, para o botão da pedra encontrá-la.
      child: Builder(builder: _tile),
    );
  }

  Widget _tile(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;
    final status = item.status.nameIn(context.l10n, category?.statusNames);
    final origin = category?.name ?? context.l10n.onlyInCollection;

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: _minHeight),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colors.border.withValues(alpha: .5)),
            ),
          ),
          child: Row(
            spacing: 14,
            children: [
              _avatar(context),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.name,
                            style: texts.bodyLarge!.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ItemWantedMark(item: item, size: 20),
                      ],
                    ),
                    Text(
                      isSelected != null
                          ? origin
                          : [
                              origin,
                              status,
                              ?item.reaction?.labelIn(context.l10n),
                            ].join(' · '),
                      style: texts.titleSmall!.copyWith(
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (isSelected case final isSelected?)
                _check(colors, isSelected)
              else
                ItemStatusButton(
                  status: item.status,
                  names: category?.statusNames,
                  color: colors.textSecondary,
                  reaction: item.reaction,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _check(AppColors colors, bool isSelected) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: isSelected ? colors.primary : colors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? colors.primary : colors.textHint,
          width: 2,
        ),
      ),
      child: isSelected
          ? Icon(LucideIcons.check, size: 18, color: colors.onPrimary)
          : null,
    );
  }

  /// A foto ou, sem ela, o ícone da categoria.
  Widget _avatar(BuildContext context) {
    final colors = CategoryColor.bandOf(
      context,
      CategoryColor.ofCategory(category?.colorKey),
    );
    final photo = item.photo;

    return Container(
      width: avatarSize,
      height: avatarSize,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: colors.base, shape: BoxShape.circle),
      child: photo != null
          ? AppPhoto(photo)
          : Icon(
              category == null
                  ? LucideIcons.layers
                  : CategoryIcon.fromKey(category!.iconKey).data,
              size: 24,
              color: colors.ink,
            ),
    );
  }
}

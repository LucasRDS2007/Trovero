import 'package:flutter/material.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// Linha de um item em listas que misturam categorias.
class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    required this.category,
    required this.onTap,
  });

  final Item item;

  /// `null` em item que está só em uma coleção.
  final Category? category;
  final VoidCallback onTap;

  static const double _minHeight = 78;
  static const double _avatarSize = 50;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;
    final status = item.status.nameIn(category?.statusNames);

    return Semantics(
      container: true,
      button: true,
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
                    Text(
                      item.name,
                      style: texts.bodyLarge!.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${category?.name ?? 'Só em coleção'} · $status',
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
              ItemStatusIcon(
                status: item.status,
                color: colors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A foto ou, sem ela, o ícone da categoria.
  Widget _avatar(BuildContext context) {
    final colors = AppColors.of(context);
    final color = category == null
        ? null
        : CategoryColor.fromKey(category!.colorKey);
    final photo = item.photo;

    return Container(
      width: _avatarSize,
      height: _avatarSize,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color?.base ?? colors.secondary,
        shape: BoxShape.circle,
      ),
      child: photo != null
          ? AppPhoto(photo)
          : Icon(
              CategoryIcon.fromKey(category?.iconKey).data,
              size: 24,
              color: color?.ink ?? colors.onSecondary,
            ),
    );
  }
}

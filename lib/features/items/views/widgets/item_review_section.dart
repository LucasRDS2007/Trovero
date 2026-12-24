import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/features/items/views/widgets/item_review_sheet.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';

/// Reação, data e comentário nos detalhes de um item concluído. Tocar abre o
/// painel para mudar.
class ItemReviewSection extends StatelessWidget {
  const ItemReviewSection({
    super.key,
    required this.item,
    required this.ink,
    required this.color,
    this.statusNames,
  });

  final Item item;
  final Color ink;

  /// Cor da categoria, se houver.
  final CategoryColor? color;

  /// Nomes dos status na categoria (ver `ItemStatus.nameIn`).
  final List<String>? statusNames;

  static const double _stone = 72;

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;
    final reaction = item.reaction;
    final small = texts.titleSmall!.copyWith(color: ink);

    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: () => ItemReviewSheet.show(context, item),
        borderRadius: BorderRadius.circular(AppSizes.lg),
        child: Row(
          spacing: AppSizes.lg,
          children: [
            if (reaction == null)
              Opacity(
                opacity: .3,
                child: ItemReactionIcon(
                  reaction: ItemReaction.hated,
                  color: ink,
                  size: _stone,
                ),
              )
            else
              ItemReactionIcon(
                reaction: reaction,
                color: CategoryColor.gemOf(context, color),
                size: _stone,
                isVivid: true,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    reaction?.labelIn(context.l10n) ?? context.l10n.reviewTitle,
                    style: texts.headlineSmall!.copyWith(color: ink),
                  ),
                  if (item.review?.comment case final comment?)
                    Text(
                      comment,
                      style: texts.titleMedium!.copyWith(
                        fontWeight: FontWeight.w400,
                        color: ink.withValues(alpha: .88),
                      ),
                    ),
                  if (item.review?.doneOn case final date?)
                    Text(
                      context.l10n.doneOn(
                        item.status.nameIn(context.l10n, statusNames),
                        date,
                      ),
                      style: small,
                    ),
                ],
              ),
            ),
            Icon(LucideIcons.pencil, size: 18, color: ink),
          ],
        ),
      ),
    );
  }
}

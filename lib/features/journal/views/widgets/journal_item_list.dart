import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_band_content.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band_list.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';

/// Itens concluídos em faixas, com a pedra da reação e o dia.
class JournalItemList extends StatelessWidget {
  const JournalItemList({super.key, required this.items, this.onTap});

  final List<Item> items;

  /// Sem ele, tocar abre o item.
  final ValueChanged<Item>? onTap;

  static const double _stoneSize = 34;

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoriesController>();
    BandColors? previous;

    return AppBandList(
      bandHeight: ItemBandContent.bandHeightOf(context),
      bands: [
        for (final item in items)
          _band(
            context,
            item,
            previous = CategoryColor.mainBandOf(context, [
              categories.colorOf(item),
            ], previous: previous),
          ),
      ],
    );
  }

  AppBandData _band(BuildContext context, Item item, BandColors colors) {
    final onTap = this.onTap;
    return AppBandData(
      id: onTap == null ? item.id : null,
      color: colors.base,
      facetColor: colors.facet,
      photo: item.photo,
      onTap: () => onTap != null
          ? onTap(item)
          : Navigator.pushNamed(context, ItemPage.route, arguments: item),
      child: _content(context, item, colors.ink),
    );
  }

  Widget _content(BuildContext context, Item item, Color ink) {
    final l10n = context.l10n;
    final texts = Theme.of(context).textTheme;
    final reaction = item.reaction;
    final details = [
      if (item.review?.doneOn case final day?) l10n.journalDay(day),
      ?reaction?.labelIn(l10n),
    ].join(' · ');

    return Row(
      spacing: AppSizes.md,
      children: [
        reaction == null
            ? ItemStatusIcon(
                status: ItemStatus.done,
                color: ink,
                size: _stoneSize,
              )
            : ItemReactionIcon(
                reaction: reaction,
                color: ink,
                size: _stoneSize,
              ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              AppFittedTitle(
                item.name,
                style: texts.headlineSmall!.copyWith(
                  color: ink,
                  fontSize: 24,
                  height: 1.05,
                ),
                maxLines: 2,
                minFontSize: 18,
                isHeader: false,
              ),
              if (details.isNotEmpty)
                Text(
                  details,
                  style: texts.titleSmall!.copyWith(color: ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

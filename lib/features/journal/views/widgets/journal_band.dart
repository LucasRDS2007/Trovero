import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/features/journal/models/journal.dart';
import 'package:trovero/features/journal/views/journal_page.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';
import 'package:trovero/shared/widgets/app_facet_circle.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';

/// Resumo do ano no Perfil: abre a tela Suas joias, na cor da categoria com mais
/// itens concluídos.
class JournalBand extends StatelessWidget {
  const JournalBand({super.key});

  static const String heroId = 'journal';
  static const double _minHeight = 164;
  static const double _stoneSize = 26;
  static const double _maxNumberWidth = 84;

  /// Pedras das últimas reações.
  static const int _maxStones = 5;

  @override
  Widget build(BuildContext context) {
    final journal = Journal(context.watch<ItemsController>().items);
    final color = context.watch<CategoriesController>().mainColorOf(
      journal.current,
    );
    final band = color == null
        ? CategoryColor.brandBand(context)
        : CategoryColor.bandOf(context, color);

    return AppBandHero.band(
      id: heroId,
      child: AppBand(
        color: band.base,
        facetColor: band.facet,
        minHeight: _minHeight,
        closed: true,
        onTap: () => Navigator.pushNamed(context, JournalPage.route),
        child: Padding(
          // A base inclinada tira espaço de baixo.
          padding: const EdgeInsets.only(bottom: AppBand.slant / 2),
          child: _content(context, journal, band),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Journal journal, BandColors band) {
    final ink = band.ink;
    final l10n = context.l10n;
    final texts = Theme.of(context).textTheme;
    final year = journal.current;
    final count = year.done.length;

    return Row(
      spacing: AppSizes.lg,
      children: [
        if (count > 0)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxNumberWidth),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$count',
                style: texts.displayLarge!.copyWith(color: ink),
              ),
            ),
          ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              AppFittedTitle(
                l10n.journalTitle,
                style: texts.headlineMedium!.copyWith(color: ink),
                maxLines: 1,
              ),
              Text(
                journal.done.isEmpty
                    ? l10n.journalBandEmpty
                    : l10n.journalDoneInYear(count, '${year.year}'),
                style: texts.titleSmall!.copyWith(color: ink),
              ),
              if (year.withReaction.isNotEmpty) _stones(year, ink),
            ],
          ),
        ),
        AppFacetCircle(
          icon: LucideIcons.chevronRight,
          color: ink,
          iconColor: band.base,
        ),
      ],
    );
  }

  Widget _stones(JournalYear year, Color ink) => ExcludeSemantics(
    child: Wrap(
      spacing: AppSizes.xs,
      children: [
        for (final item in year.withReaction.take(_maxStones))
          ItemReactionIcon(
            reaction: item.reaction!,
            color: ink,
            size: _stoneSize,
          ),
      ],
    ),
  );
}

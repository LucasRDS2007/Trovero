import 'package:trovero/l10n/l10n.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/controllers/collection_search_controller.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/collection_summary.dart';
import 'package:trovero/features/collections/views/collection_form_page.dart';
import 'package:trovero/features/collections/views/collection_page.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/features/sync/views/first_load_view.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_content.dart';
import 'package:trovero/shared/widgets/app_band_list.dart';
import 'package:trovero/shared/widgets/app_ghost_bands.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';
import 'package:trovero/shared/widgets/app_invite_band.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';
import 'package:trovero/shared/widgets/app_search_field.dart';

/// Área Coleções, a segunda da `HomePage`.
class CollectionsView extends StatelessWidget {
  const CollectionsView({super.key});

  /// A capa ocupa parte da faixa, então o nome pode precisar de duas linhas.
  static const int _titleLines = 2;

  void _create(BuildContext context) =>
      Navigator.pushNamed(context, CollectionFormPage.route);

  void _open(BuildContext context, CollectionSummary summary) {
    // Senão, o teclado da busca reabre ao voltar.
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.pushNamed(context, CollectionPage.route, arguments: summary);
  }

  @override
  Widget build(BuildContext context) {
    // No tutorial não há sincronização.
    if (context.watch<SyncController?>()?.isFirstLoad ?? false) {
      return FirstLoadView(title: context.l10n.collections);
    }
    final isEmpty = context.watch<CollectionsController>().summaries.isEmpty;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: isEmpty
            ? _empty(context, constraints.maxHeight)
            : _list(context),
      ),
    );
  }

  Widget _empty(BuildContext context, double height) {
    return Column(
      children: [
        AppPageTitle(title: context.l10n.collections),
        AppInviteBand(
          title: context.l10n.collectionsEmptyTitle,
          message: context.l10n.collectionsEmptyMessage,
          onTap: () => _create(context),
        ),
        AppGhostBands(
          height: math.max(
            MediaQuery.paddingOf(context).bottom,
            height - AppPageTitle.heightOf(context) - AppInviteBand.minHeight,
          ),
        ),
      ],
    );
  }

  Widget _list(BuildContext context) {
    final search = context.watch<CollectionSearchController>();
    final results = search.results;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageTitle(
          title: context.l10n.collections,
          actions: [
            AppIconButton(
              icon: search.isOpen ? LucideIcons.searchX : LucideIcons.search,
              tooltip: search.isOpen
                  ? context.l10n.closeSearch
                  : context.l10n.searchCollections,
              onPressed: search.toggle,
            ),
            AppIconButton(
              icon: LucideIcons.plus,
              tooltip: context.l10n.newCollection,
              onPressed: () => _create(context),
            ),
          ],
        ),
        if (search.isOpen)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.xl,
              AppSizes.xs,
              AppSizes.xl,
              AppSizes.md,
            ),
            child: AppSearchField(
              controller: search.query,
              hint: context.l10n.searchCollectionsHint,
              autofocus: true,
            ),
          ),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
            child: Text(
              context.l10n.noCollectionFound,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else
          _bands(context, results),
      ],
    );
  }

  Widget _bands(BuildContext context, List<CollectionSummary> summaries) {
    final colorOf = context.watch<CategoriesController>().colorOf;
    final height = math.max(
      AppBand.photoHeight,
      AppBandContent.bandHeightOf(context, titleLines: _titleLines),
    );

    final bands = <AppBandData>[];
    BandColors? previous;
    for (final summary in summaries) {
      final mainColors = summary.mainColors(colorOf);
      final colors = CategoryColor.mainBandOf(
        context,
        mainColors,
        previous: previous,
      );
      previous = colors;

      bands.add(
        AppBandData(
          id: summary.collection.id,
          color: colors.base,
          facetColor: colors.facet,
          photo: summary.collection.photo,
          coverColors: CategoryColor.coverOf(
            context,
            mainColors,
            hasPhoto: summary.collection.photo != null,
          ),
          onTap: () => _open(context, summary),
          child: AppBandContent(
            icon: LucideIcons.layers,
            title: summary.collection.name,
            subtitle: context.l10n.itemCount(summary.items.length),
            ink: colors.ink,
            titleLines: _titleLines,
          ),
        ),
      );
    }

    return AppBandList(
      bandHeight: height,
      bottomInset: MediaQuery.paddingOf(context).bottom + AppSizes.xl,
      bands: bands,
    );
  }
}

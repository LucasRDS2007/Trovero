import 'package:trovero/l10n/l10n.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/categories/views/category_page.dart';
import 'package:trovero/features/items/controllers/item_draw_controller.dart';
import 'package:trovero/features/items/views/item_draw_page.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/search/views/search_page.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/features/sync/views/first_load_view.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_band_content.dart';
import 'package:trovero/shared/widgets/app_band_list.dart';
import 'package:trovero/shared/widgets/app_floating_button.dart';
import 'package:trovero/shared/widgets/app_ghost_bands.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';
import 'package:trovero/shared/widgets/app_invite_band.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';

/// Área Categorias, a primeira da `HomePage`.
class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  void _create(BuildContext context) =>
      Navigator.pushNamed(context, CategoryFormPage.route);

  void _open(BuildContext context, CategorySummary summary) =>
      Navigator.pushNamed(context, CategoryPage.route, arguments: summary);

  @override
  Widget build(BuildContext context) {
    // No tutorial não há sincronização.
    if (context.watch<SyncController?>()?.isFirstLoad ?? false) {
      return FirstLoadView(title: context.l10n.categories);
    }
    final summaries = context.watch<CategoriesController>().summaries;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight =
            constraints.maxHeight - AppPageTitle.heightOf(context);
        return summaries.isEmpty
            ? _empty(context, availableHeight)
            : _list(context, summaries);
      },
    );
  }

  Widget _empty(BuildContext context, double availableHeight) {
    return SingleChildScrollView(
      child: Column(
        children: [
          AppPageTitle(title: context.l10n.categories),
          AppInviteBand(
            title: context.l10n.categoriesEmptyTitle,
            message: context.l10n.categoriesEmptyMessage,
            onTap: () => _create(context),
          ),
          AppGhostBands(
            height: math.max(
              MediaQuery.paddingOf(context).bottom,
              availableHeight - AppInviteBand.minHeight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, List<CategorySummary> summaries) {
    final items = context.watch<ItemsController>().items;

    return AppFloatingButton(
      label: context.l10n.newItem,
      onPressed: () => ItemFormPage.create(
        context,
        categoryId: context.read<CategoriesController>().onlyCategoryId,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            AppPageTitle(
              title: context.l10n.categories,
              actions: [
                if (ItemDrawController.canDraw(items))
                  AppIconButton(
                    icon: LucideIcons.dices,
                    tooltip: context.l10n.draw,
                    onPressed: () => ItemDrawPage.open(context, items),
                  ),
                AppIconButton(
                  icon: LucideIcons.search,
                  tooltip: context.l10n.searchEverything,
                  onPressed: () =>
                      Navigator.pushNamed(context, SearchPage.route),
                ),
                AppIconButton(
                  icon: LucideIcons.plus,
                  tooltip: context.l10n.newCategory,
                  onPressed: () => _create(context),
                ),
              ],
            ),
            AppBandList(
              bandHeight: AppBandContent.bandHeightOf(context),
              bottomInset: AppFloatingButton.clearanceOf(context),
              bands: [for (final summary in summaries) _band(context, summary)],
            ),
          ],
        ),
      ),
    );
  }

  AppBandData _band(BuildContext context, CategorySummary summary) {
    final color = CategoryColor.fromKey(summary.category.colorKey);
    return AppBandData(
      id: summary.category.id,
      color: color.base,
      facetColor: color.facet,
      onTap: () => _open(context, summary),
      child: AppBandContent(
        icon: CategoryIcon.fromKey(summary.category.iconKey).data,
        title: summary.category.name,
        subtitle: summary.descriptionIn(context.l10n),
        ink: color.ink,
      ),
    );
  }
}

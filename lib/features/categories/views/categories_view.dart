import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/categories/views/category_page.dart';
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

  static const String _title = 'Categorias';

  void _create(BuildContext context) =>
      Navigator.pushNamed(context, CategoryFormPage.route);

  void _open(BuildContext context, CategorySummary summary) =>
      Navigator.pushNamed(context, CategoryPage.route, arguments: summary);

  @override
  Widget build(BuildContext context) {
    if (context.watch<SyncController>().isFirstLoad) {
      return const FirstLoadView(title: _title);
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
          const AppPageTitle(title: _title),
          AppInviteBand(
            title: 'Crie sua primeira categoria',
            message:
                'Livros, filmes, lugares. Você escolhe o tema e lapida do seu jeito.',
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
    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            child: Column(
              children: [
                AppPageTitle(
                  title: _title,
                  actions: [
                    AppIconButton(
                      icon: LucideIcons.search,
                      tooltip: 'Buscar em tudo',
                      onPressed: () =>
                          Navigator.pushNamed(context, SearchPage.route),
                    ),
                    AppIconButton(
                      icon: LucideIcons.plus,
                      tooltip: 'Nova categoria',
                      onPressed: () => _create(context),
                    ),
                  ],
                ),
                AppBandList(
                  bandHeight: AppBandContent.bandHeightOf(context),
                  bottomInset: AppFloatingButton.clearanceOf(context),
                  bands: [
                    for (final summary in summaries) _band(context, summary),
                  ],
                ),
              ],
            ),
          ),
        ),
        AppFloatingButton(
          label: 'Novo item',
          onPressed: () => ItemFormPage.create(
            context,
            // Com uma categoria só, não há o que escolher.
            categoryId: summaries.length == 1
                ? summaries.single.category.id
                : null,
          ),
        ),
      ],
    );
  }

  AppBandData _band(BuildContext context, CategorySummary summary) {
    final color = CategoryColor.fromKey(summary.category.colorKey);
    return AppBandData(
      color: color.base,
      facetColor: color.facet,
      onTap: () => _open(context, summary),
      child: AppBandContent(
        icon: CategoryIcon.fromKey(summary.category.iconKey).data,
        title: summary.category.name,
        subtitle: summary.description,
        ink: color.ink,
      ),
    );
  }
}

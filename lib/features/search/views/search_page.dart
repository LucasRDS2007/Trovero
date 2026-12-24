import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/collection_summary.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/features/items/views/widgets/item_tile.dart';
import 'package:trovero/features/search/controllers/item_search_controller.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_chip.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';
import 'package:trovero/shared/widgets/app_search_field.dart';

/// Busca em todos os itens, com filtros por status, categoria e coleção.
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  static const String route = '/search';

  static const EdgeInsets _margin = EdgeInsets.symmetric(
    horizontal: AppSizes.xl,
  );

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ItemSearchController>();
    final results = controller.results;

    // Rola tudo junto: com o teclado aberto em tela baixa, sobra pouco espaço.
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(child: _header(context, controller)),
            if (results.isEmpty)
              SliverToBoxAdapter(child: _empty(context, controller))
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSizes.xl,
                  0,
                  AppSizes.xl,
                  MediaQuery.paddingOf(context).bottom + AppSizes.xl,
                ),
                sliver: SliverList.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) =>
                      _tile(context, results[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, ItemSearchController controller) {
    return Padding(
      padding: EdgeInsets.only(top: AppSizes.sm, bottom: AppSizes.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.md,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: AppSizes.xl),
            child: Row(
              spacing: 4,
              children: [
                AppIconButton(
                  icon: LucideIcons.chevronLeft,
                  tooltip: context.l10n.back,
                  onPressed: () => Navigator.maybePop(context),
                ),
                Expanded(
                  child: AppSearchField(
                    controller: controller.query,
                    hint: context.l10n.searchYourItems,
                    autofocus: true,
                  ),
                ),
              ],
            ),
          ),
          _filters(context, controller),
        ],
      ),
    );
  }

  Widget _filters(BuildContext context, ItemSearchController controller) {
    final categories = context.watch<CategoriesController>();
    // Com uma categoria escolhida, valem os nomes de status dela.
    final statusNames = categories
        .byId(controller.categoryId)
        ?.category
        .statusNames;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: _margin,
      child: Row(
        spacing: 8,
        children: [
          for (final status in ItemStatus.defaults)
            AppChip(
              label: status.nameIn(context.l10n, statusNames),
              icon: (color, size) =>
                  ItemStatusIcon(status: status, color: color, size: size),
              isSelected: controller.status == status,
              onTap: () => controller.toggleStatus(status),
            ),
          for (final summary in categories.summaries)
            AppChip(
              label: summary.category.name,
              icon: (color, size) => Icon(
                CategoryIcon.fromKey(summary.category.iconKey).data,
                color: color,
                size: size,
              ),
              color: CategoryColor.fromKey(summary.category.colorKey),
              isSelected: controller.categoryId == summary.category.id,
              onTap: () => controller.toggleCategory(summary.category.id),
            ),
          for (final CollectionSummary(:collection)
              in context.watch<CollectionsController>().summaries)
            AppChip(
              label: collection.name,
              icon: (color, size) =>
                  Icon(LucideIcons.layers, color: color, size: size),
              isSelected: controller.collectionId == collection.id,
              onTap: () => controller.toggleCollection(collection.id),
            ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, Item item) {
    return ItemTile(
      item: item,
      category: context
          .watch<CategoriesController>()
          .byId(item.categoryId)
          ?.category,
      onTap: () {
        // Senão, o teclado reabre ao voltar.
        FocusManager.instance.primaryFocus?.unfocus();
        Navigator.pushNamed(context, ItemPage.route, arguments: item);
      },
    );
  }

  Widget _empty(BuildContext context, ItemSearchController controller) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.xl),
      child: Semantics(
        liveRegion: true,
        child: Text(
          controller.hasItems
              ? context.l10n.searchNothingFound
              : context.l10n.searchNoItems,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

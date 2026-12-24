import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/collection_summary.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/collections/views/collection_form_page.dart';
import 'package:trovero/features/collections/views/collection_page.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_facets.dart';
import 'package:trovero/shared/widgets/app_options_sheet.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// Nos detalhes de um item: as coleções dele e o botão de mudar quais são.
class ItemCollectionsSection extends StatelessWidget {
  const ItemCollectionsSection({
    super.key,
    required this.item,
    required this.ink,
    required this.onDelete,
  });

  final Item item;
  final Color ink;

  /// Para o item sem categoria que sai da última coleção.
  final VoidCallback onDelete;

  static const double _height = 52;
  static const double _coverSize = 38;

  /// Vai para a área Coleções, em vez de empilhar telas: uma coleção leva aos
  /// itens, e eles, de volta às coleções.
  void _open(BuildContext context, CollectionSummary summary) {
    context.read<HomeController>().select(HomeTab.collections);
    AppBandHero.skip(
      () => Navigator.pushNamedAndRemoveUntil(
        context,
        CollectionPage.route,
        ModalRoute.withName(HomePage.route),
        arguments: summary,
      ),
    );
  }

  /// Mostra todas as coleções. Tocar em uma coloca o item nela ou tira.
  Future<void> _change(BuildContext context) async {
    final controller = context.read<CollectionsController>();
    if (controller.summaries.isEmpty) return _create(context);

    final choice = await AppOptionsSheet.show<({ItemCollection? collection})>(
      context,
      title: context.l10n.whichCollections,
      options: [
        for (final CollectionSummary(:collection) in controller.summaries)
          AppSheetOption(
            value: (collection: collection),
            icon: LucideIcons.layers,
            label: collection.name,
            isSelected: item.collectionIds.contains(collection.id),
          ),
        AppSheetOption(
          value: const (collection: null),
          icon: LucideIcons.plus,
          label: context.l10n.newCollection,
        ),
      ],
    );
    if (choice == null || !context.mounted) return;

    final collection = choice.collection;
    if (collection == null) return _create(context);
    if (!item.collectionIds.contains(collection.id)) {
      return controller.addItems(collection, [item]);
    }
    if (item.isOnlyInOneCollection) return _askWhereTo(context, collection);
    await controller.removeItem(collection, item);
  }

  Future<void> _create(BuildContext context) async {
    final controller = context.read<CollectionsController>();
    final created = await Navigator.pushNamed(
      context,
      CollectionFormPage.route,
    );
    if (created is ItemCollection) await controller.addItems(created, [item]);
  }

  /// Sem categoria e sem coleção, o item não apareceria em lugar nenhum.
  Future<void> _askWhereTo(
    BuildContext context,
    ItemCollection collection,
  ) async {
    final controller = context.read<CollectionsController>();
    final categories = context.read<CategoriesController>().summaries;

    final choice = await AppOptionsSheet.show<({String? categoryId})>(
      context,
      title: categories.isEmpty
          ? context.l10n.onlyExistsIn(collection.name)
          : context.l10n.whichCategory,
      options: [
        for (final summary in categories)
          AppSheetOption(
            value: (categoryId: summary.category.id),
            icon: CategoryIcon.fromKey(summary.category.iconKey).data,
            label: summary.category.name,
          ),
        AppSheetOption(
          value: const (categoryId: null),
          icon: LucideIcons.trash2,
          label: context.l10n.deleteItem,
          isDestructive: true,
        ),
      ],
    );
    if (choice == null) return;
    if (choice.categoryId == null) return onDelete();
    await controller.removeItem(
      collection,
      item,
      categoryId: choice.categoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final summaries = context.watch<CollectionsController>().of(item);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.sm,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.l10n.collections,
            style: Theme.of(context).textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final summary in summaries) _chip(context, summary),
            IconButton(
              onPressed: () => _change(context),
              tooltip: summaries.isEmpty
                  ? context.l10n.addToCollection
                  : context.l10n.changeCollections,
              icon: const Icon(LucideIcons.plus, size: 24),
              color: ink,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.of(context).surface,
                fixedSize: const Size.square(_height),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, CollectionSummary summary) {
    final photo = summary.collection.photo;
    final mainColors = summary.mainColors(
      context.watch<CategoriesController>().colorOf,
    );
    final main = CategoryColor.mainBandOf(context, mainColors);
    final colors = mainColors.length > 1
        ? CategoryColor.basesOf(context, mainColors)
        : [main.base, main.facet];

    return Semantics(
      container: true,
      button: true,
      child: Material(
        color: AppColors.of(context).surface,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context, summary),
          child: Container(
            constraints: const BoxConstraints(minHeight: _height),
            padding: const EdgeInsets.only(left: 8, right: AppSizes.xl),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSizes.sm,
              children: [
                ClipOval(
                  child: SizedBox.square(
                    dimension: _coverSize,
                    child: photo == null ? AppFacets(colors) : AppPhoto(photo),
                  ),
                ),
                Flexible(
                  child: Text(
                    summary.collection.name,
                    style: Theme.of(context).textTheme.labelMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

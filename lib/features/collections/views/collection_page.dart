import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/controllers/collections_controller.dart';
import 'package:trovero/features/collections/models/collection_summary.dart';
import 'package:trovero/features/collections/views/add_items_page.dart';
import 'package:trovero/features/collections/views/collection_form_page.dart';
import 'package:trovero/features/collections/views/widgets/collection_card.dart';
import 'package:trovero/features/home/views/home_bottom_bar.dart';
import 'package:trovero/features/items/controllers/item_draw_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/item_draw_page.dart';
import 'package:trovero/features/items/views/widgets/item_band_content.dart';
import 'package:trovero/features/items/views/widgets/item_status_area.dart';
import 'package:trovero/features/items/views/widgets/item_taps.dart';
import 'package:trovero/features/share/views/share_card_page.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';
import 'package:trovero/shared/widgets/app_band_list.dart';
import 'package:trovero/shared/widgets/app_confirm_dialog.dart';
import 'package:trovero/shared/widgets/app_floating_button.dart';
import 'package:trovero/shared/widgets/app_header.dart';
import 'package:trovero/shared/widgets/app_options_sheet.dart';

/// Coleção aberta, com os itens dela.
class CollectionPage extends StatelessWidget {
  const CollectionPage({super.key, required this.summary});

  static const String route = '/collection';

  /// Como a coleção estava ao abrir a tela.
  final CollectionSummary summary;

  Future<void> _delete(BuildContext context, CollectionSummary summary) async {
    final controller = context.read<CollectionsController>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: context.l10n.deleteTitle(summary.collection.name),
      message: summary.deleteMessageIn(context.l10n),
      confirmLabel: context.l10n.deleteCollection,
    );
    if (!confirmed || !context.mounted) return;
    // Um item excluído antes daqui não teria mais para onde voltar.
    ScaffoldMessenger.of(context).clearSnackBars();
    AppBandHero.skip(() => Navigator.pop(context));
    await controller.delete(summary);
  }

  void _share(BuildContext context, CollectionSummary summary) {
    final ShareCard card = (
      build: (format) => CollectionCard(summary: summary, format: format),
      photoCount: 1,
      hasComment: false,
    );
    context.read<UsageLog>().log(UsageEvent.cardOpened, {
      'card': ShareCardKind.collection,
    });
    Navigator.pushNamed(context, ShareCardPage.route, arguments: card);
  }

  @override
  Widget build(BuildContext context) {
    // Depois de excluída, mostra a última versão enquanto a tela fecha.
    final current =
        context.watch<CollectionsController>().byId(summary.collection.id) ??
        summary;
    final collection = current.collection;
    final isEmpty = current.items.isEmpty;
    final colors = current.mainColors(
      context.watch<CategoriesController>().colorOf,
    );

    return Scaffold(
      extendBody: true,
      // Sem campos aqui: o teclado da tela anterior não pode encolher esta.
      resizeToAvoidBottomInset: false,
      bottomNavigationBar: const HomeBottomBar(),
      body: SafeArea(
        bottom: false,
        child: Builder(
          builder: (context) => AppFloatingButton(
            label: context.l10n.addItems,
            onPressed: () => Navigator.pushNamed(
              context,
              AddItemsPage.route,
              arguments: collection,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppBandHero.header(
                    id: collection.id,
                    child: AppHeader(
                      title: collection.name,
                      subtitle: [
                        ?collection.description,
                        context.l10n.itemCount(current.items.length),
                      ].join('\n'),
                      isLargeTitle: true,
                      color: colors.firstOrNull,
                      isLoose: !isEmpty && colors.first == null,
                      // Uma cor só já é a do próprio cabeçalho. Com foto, a
                      // principal também.
                      coverColors: colors.length < 2
                          ? const []
                          : collection.photo == null
                          ? CategoryColor.basesOf(context, colors)
                          : CategoryColor.coverOf(
                              context,
                              colors,
                              hasPhoto: true,
                            ),
                      photo: collection.photo,
                      style: isEmpty
                          ? AppHeaderStyle.slanted
                          : AppHeaderStyle.flat,
                      actions: [
                        if (ItemDrawController.canDraw(current.items))
                          (
                            icon: LucideIcons.dices,
                            tooltip: context.l10n.draw,
                            onPressed: () =>
                                ItemDrawPage.open(context, current.items),
                          ),
                      ],
                      menu: [
                        if (!isEmpty)
                          AppSheetOption(
                            icon: LucideIcons.share2,
                            label: context.l10n.share,
                            value: () => _share(context, current),
                          ),
                        AppSheetOption(
                          icon: LucideIcons.pencil,
                          label: context.l10n.editCollection,
                          value: () => Navigator.pushNamed(
                            context,
                            CollectionFormPage.route,
                            arguments: current,
                          ),
                        ),
                        AppSheetOption(
                          icon: LucideIcons.trash2,
                          label: context.l10n.deleteCollection,
                          isDestructive: true,
                          value: () => _delete(context, current),
                        ),
                      ],
                    ),
                  ),
                  if (isEmpty)
                    _empty(context)
                  else
                    _items(context, current, colors),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.xl,
        AppSizes.xl,
        AppSizes.xl,
        AppFloatingButton.clearanceOf(context),
      ),
      child: Text(
        context.l10n.collectionEmpty,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  Widget _items(
    BuildContext context,
    CollectionSummary summary,
    List<CategoryColor?> headerColors,
  ) {
    final categories = context.watch<CategoriesController>();
    final bands = <AppBandData>[];
    var previous = CategoryColor.mainBandOf(context, headerColors);
    for (final item in summary.items) {
      final category = categories.byId(item.categoryId)?.category;
      final colors = CategoryColor.mainBandOf(context, [
        categories.colorOf(item),
      ], previous: previous);
      previous = colors;
      bands.add(
        _band(context, item, colors, category?.name, category?.statusNames),
      );
    }

    return Transform.translate(
      // A primeira faixa se encaixa sobre a base do cabeçalho.
      offset: const Offset(0, -AppBand.slant),
      child: AppBandList(
        firstIndex: 1,
        bandHeight: ItemBandContent.bandHeightOf(context),
        bottomInset: AppFloatingButton.clearanceOf(context),
        bands: bands,
      ),
    );
  }

  AppBandData _band(
    BuildContext context,
    Item item,
    BandColors colors,
    String? categoryName,
    List<String>? statusNames,
  ) {
    final photo = item.photo;
    return AppBandData(
      id: item.id,
      wrap: (band) =>
          ItemStatusArea(item: item, statusNames: statusNames, child: band),
      color: colors.base,
      facetColor: colors.facet,
      photo: photo,
      height: photo == null ? null : ItemBandContent.photoBandHeightOf(context),
      onTap: () => ItemTaps.tap(context, item),
      child: ItemBandContent(
        item: item,
        ink: colors.ink,
        subtitle: categoryName ?? item.withoutCategoryLabelIn(context.l10n),
        statusNames: statusNames,
      ),
    );
  }
}

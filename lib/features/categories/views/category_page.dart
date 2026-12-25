import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/home/views/home_bottom_bar.dart';
import 'package:trovero/features/items/controllers/item_draw_controller.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/views/item_draw_page.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/items/views/widgets/item_band_content.dart';
import 'package:trovero/features/items/views/widgets/item_status_area.dart';
import 'package:trovero/features/items/views/widgets/item_taps.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';
import 'package:trovero/shared/widgets/app_band_list.dart';
import 'package:trovero/shared/widgets/app_confirm_dialog.dart';
import 'package:trovero/shared/widgets/app_floating_button.dart';
import 'package:trovero/shared/widgets/app_header.dart';
import 'package:trovero/shared/widgets/app_options_sheet.dart';

/// Categoria aberta, com os itens dela.
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.summary});

  static const String route = '/category';

  /// Como a categoria estava ao abrir a tela.
  final CategorySummary summary;

  Future<void> _delete(BuildContext context, CategorySummary summary) async {
    final controller = context.read<CategoriesController>();
    final l10n = context.l10n;
    final count = summary.items.length;

    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.deleteTitle(summary.category.name),
      message: l10n.deleteCategoryMessage(count),
      confirmLabel: l10n.deleteCategoryConfirm(count),
    );
    if (!confirmed || !context.mounted) return;
    // Um item excluído antes daqui não teria mais para onde voltar.
    ScaffoldMessenger.of(context).clearSnackBars();
    AppBandHero.skip(() => Navigator.pop(context));
    await controller.delete(summary);
  }

  Future<void> _changeOrder(BuildContext context) async {
    final controller = context.read<ItemsController>();
    final categoryId = summary.category.id;
    final current = controller.orderOf(categoryId);

    final order = await AppOptionsSheet.show(
      context,
      title: context.l10n.orderBy,
      options: [
        for (final (order, icon, label) in [
          (ItemOrder.status, LucideIcons.gem, context.l10n.orderByStatus),
          (
            ItemOrder.reaction,
            LucideIcons.sparkles,
            context.l10n.orderByReaction,
          ),
          (ItemOrder.recent, LucideIcons.clock, context.l10n.orderByRecent),
          (ItemOrder.name, LucideIcons.arrowDownAZ, context.l10n.orderByName),
        ])
          AppSheetOption(
            value: order,
            icon: icon,
            label: label,
            isSelected: order == current,
          ),
      ],
    );
    if (order != null) await controller.setOrder(categoryId, order);
  }

  @override
  Widget build(BuildContext context) {
    // Depois de excluída, mostra a última versão enquanto a tela fecha.
    final current =
        context.watch<CategoriesController>().byId(summary.category.id) ??
        summary;
    final category = current.category;
    final color = CategoryColor.fromKey(category.colorKey);

    return Scaffold(
      extendBody: true,
      // Sem campos aqui: o teclado da tela anterior não pode encolher esta.
      resizeToAvoidBottomInset: false,
      backgroundColor: color.pageBackground(context),
      bottomNavigationBar: const HomeBottomBar(),
      body: SafeArea(
        bottom: false,
        child: Builder(
          builder: (context) => AppFloatingButton(
            label: context.l10n.newItem,
            onPressed: () =>
                ItemFormPage.create(context, categoryId: category.id),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppBandHero.header(
                    id: category.id,
                    child: AppHeader(
                      title: category.name,
                      subtitle: context.l10n.itemCount(current.items.length),
                      color: color,
                      style: _headerStyle(current),
                      actions: [
                        if (ItemDrawController.canDraw(current.items))
                          (
                            icon: LucideIcons.dices,
                            tooltip: context.l10n.draw,
                            onPressed: () =>
                                ItemDrawPage.open(context, current.items),
                          ),
                        if (current.items.length > 1)
                          (
                            icon: LucideIcons.arrowUpDown,
                            tooltip: context.l10n.changeOrder,
                            onPressed: () => _changeOrder(context),
                          ),
                      ],
                      menu: [
                        AppSheetOption(
                          icon: LucideIcons.pencil,
                          label: context.l10n.editCategory,
                          value: () => Navigator.pushNamed(
                            context,
                            CategoryFormPage.route,
                            arguments: category,
                          ),
                        ),
                        AppSheetOption(
                          icon: LucideIcons.trash2,
                          label: context.l10n.deleteCategory,
                          isDestructive: true,
                          value: () => _delete(context, current),
                        ),
                      ],
                    ),
                  ),
                  if (current.items.isEmpty)
                    _empty(context, color)
                  else
                    _items(context, current, color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  AppHeaderStyle _headerStyle(CategorySummary summary) =>
      summary.items.isEmpty ? AppHeaderStyle.slanted : AppHeaderStyle.flat;

  Widget _empty(BuildContext context, CategoryColor color) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.xl,
        AppSizes.xl,
        AppSizes.xl,
        AppFloatingButton.clearanceOf(context),
      ),
      child: Text(
        context.l10n.categoryEmpty,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium!.copyWith(color: color.inkOnPage(context)),
      ),
    );
  }

  Widget _items(
    BuildContext context,
    CategorySummary summary,
    CategoryColor color,
  ) {
    final order = context.watch<ItemsController>().orderOf(summary.category.id);

    return Transform.translate(
      // A primeira faixa se encaixa sobre a base do cabeçalho.
      offset: const Offset(0, -AppBand.slant),
      child: AppBandList(
        firstIndex: 1,
        bandHeight: ItemBandContent.bandHeightOf(context),
        bottomInset: AppFloatingButton.clearanceOf(context),
        bands: [
          for (final (index, item) in summary.itemsIn(order).indexed)
            _band(context, item, index, color, summary.category),
        ],
      ),
    );
  }

  AppBandData _band(
    BuildContext context,
    Item item,
    int index,
    CategoryColor color,
    Category category,
  ) {
    final statusNames = category.statusNames;
    final tint = color.tint(context, index);
    final photo = item.photo;
    return AppBandData(
      id: item.id,
      wrap: (band) =>
          ItemStatusArea(item: item, statusNames: statusNames, child: band),
      color: tint.base,
      facetColor: tint.facet,
      photo: photo,
      height: photo == null ? null : ItemBandContent.photoBandHeightOf(context),
      onTap: () => ItemTaps.tap(context, item),
      child: ItemBandContent(
        item: item,
        showProgress: category.tracksProgress,
        ink: color.inkOnPage(context),
        statusNames: statusNames,
      ),
    );
  }
}

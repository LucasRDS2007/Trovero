import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/home/views/home_bottom_bar.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_order.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/items/views/item_page.dart';
import 'package:trovero/features/items/views/widgets/item_band_content.dart';
import 'package:trovero/features/items/views/widgets/item_status_area.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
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
    final name = summary.category.name;
    final (message, confirmLabel) = switch (summary.items.length) {
      0 => ('Ela não tem itens. Não dá para desfazer.', 'Excluir categoria'),
      1 => (
        'O item desta categoria também será excluído e vai sair das suas '
            'coleções. Não dá para desfazer.',
        'Excluir categoria e item',
      ),
      final count => (
        'Os $count itens desta categoria também serão excluídos e vão sair das '
            'suas coleções. Não dá para desfazer.',
        'Excluir categoria e itens',
      ),
    };

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Excluir $name?',
      message: message,
      confirmLabel: confirmLabel,
    );
    if (!confirmed || !context.mounted) return;
    Navigator.pop(context);
    await controller.delete(summary);
  }

  Future<void> _changeOrder(BuildContext context) async {
    final controller = context.read<ItemsController>();
    final categoryId = summary.category.id;
    final current = controller.orderOf(categoryId);

    final order = await AppOptionsSheet.show(
      context,
      title: 'Ordenar por',
      options: [
        for (final (order, icon, label) in const [
          (ItemOrder.status, LucideIcons.gem, 'Status'),
          (ItemOrder.recent, LucideIcons.clock, 'Mais recentes'),
          (ItemOrder.name, LucideIcons.arrowDownAZ, 'Nome'),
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
          builder: (context) => Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppHeader(
                        title: category.name,
                        subtitle: current.countLabel,
                        color: color,
                        style: _headerStyle(current),
                        actions: [
                          if (current.items.length > 1)
                            (
                              icon: LucideIcons.arrowUpDown,
                              tooltip: 'Mudar ordem',
                              onPressed: () => _changeOrder(context),
                            ),
                          (
                            icon: LucideIcons.pencil,
                            tooltip: 'Editar categoria',
                            onPressed: () => Navigator.pushNamed(
                              context,
                              CategoryFormPage.route,
                              arguments: category,
                            ),
                          ),
                          (
                            icon: LucideIcons.trash2,
                            tooltip: 'Excluir categoria',
                            onPressed: () => _delete(context, current),
                          ),
                        ],
                      ),
                      if (current.items.isEmpty)
                        _empty(context, color)
                      else
                        _items(context, current, color),
                    ],
                  ),
                ),
              ),
              AppFloatingButton(
                label: 'Novo item',
                onPressed: () =>
                    ItemFormPage.create(context, categoryId: category.id),
              ),
            ],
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
        'Nada por aqui ainda. Toque em Novo item para começar a lapidar.',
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
            _band(context, item, index, color, summary.category.statusNames),
        ],
      ),
    );
  }

  AppBandData _band(
    BuildContext context,
    Item item,
    int index,
    CategoryColor color,
    List<String>? statusNames,
  ) {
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
      onTap: () =>
          Navigator.pushNamed(context, ItemPage.route, arguments: item),
      child: ItemBandContent(
        item: item,
        ink: color.inkOnPage(context),
        statusNames: statusNames,
      ),
    );
  }
}

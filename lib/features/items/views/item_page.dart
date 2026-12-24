import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/views/widgets/item_collections_section.dart';
import 'package:trovero/features/home/views/home_bottom_bar.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_link.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/items/views/widgets/item_review_section.dart';
import 'package:trovero/features/items/views/widgets/item_review_sheet.dart';
import 'package:trovero/features/items/views/widgets/item_status_picker.dart';
import 'package:trovero/features/photos/views/photo_picker.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_confirm_dialog.dart';
import 'package:trovero/shared/widgets/app_header.dart';

/// Detalhes de um item.
class ItemPage extends StatelessWidget {
  const ItemPage({super.key, required this.item});

  static const String route = '/item';

  /// Como o item estava ao abrir a tela.
  final Item item;

  Future<void> _setStatus(
    BuildContext context,
    Item item,
    ItemStatus status,
  ) async {
    final items = context.read<ItemsController>();
    final showHint = await items.setStatusFromDetails(item, status);
    if (!context.mounted) return;

    if (status == ItemStatus.done && item.status != status) {
      await ItemReviewSheet.show(context, items.byId(item.id) ?? item);
    }
    if (!showHint || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 6),
        content: Text('Dica: segure o item na lista para mudar mais rápido.'),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Item item) async {
    final controller = context.read<ItemsController>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Excluir ${item.name}?',
      message: item.collectionIds.isEmpty
          ? 'Não dá para desfazer.'
          : 'Ele também vai sair das suas coleções. Não dá para desfazer.',
      confirmLabel: 'Excluir item',
    );
    if (!confirmed || !context.mounted) return;
    Navigator.pop(context);
    await controller.delete(item);
  }

  void _changePhoto(BuildContext context, Item item, CategoryColor? color) {
    final controller = context.read<ItemsController>();
    PhotoPicker.show(
      context,
      current: item.photo,
      name: item.name,
      color: color,
      onChanged: (photo) => controller.setPhoto(item, photo),
    );
  }

  Future<void> _openLink(BuildContext context, String link) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await ItemLink.open(link)) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir esse link.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Depois de excluído, mostra a última versão enquanto a tela fecha.
    final current = context.watch<ItemsController>().byId(item.id) ?? item;
    final category = context
        .watch<CategoriesController>()
        .byId(current.categoryId)
        ?.category;
    final color = category == null
        ? null
        : CategoryColor.fromKey(category.colorKey);

    return Scaffold(
      extendBody: true,
      // Sem campos aqui: o teclado da tela anterior não pode encolher esta.
      resizeToAvoidBottomInset: false,
      backgroundColor: color?.pageBackground(context),
      bottomNavigationBar: const HomeBottomBar(),
      body: SafeArea(
        bottom: false,
        child: Builder(
          builder: (context) => SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + AppSizes.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppHeader(
                  title: current.name,
                  subtitle: category?.name ?? current.withoutCategoryLabel,
                  isLoose: category == null,
                  color: color,
                  style: AppHeaderStyle.hero,
                  photo: current.photo,
                  actions: [
                    (
                      icon: LucideIcons.image,
                      tooltip: current.photo == null
                          ? 'Usar foto'
                          : 'Mudar foto',
                      onPressed: () => _changePhoto(context, current, color),
                    ),
                    (
                      icon: LucideIcons.pencil,
                      tooltip: 'Editar item',
                      onPressed: () => ItemFormPage.edit(context, current),
                    ),
                    (
                      icon: LucideIcons.trash2,
                      tooltip: 'Excluir item',
                      onPressed: () => _delete(context, current),
                    ),
                  ],
                ),
                Container(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.xl,
                    14,
                    AppSizes.xl,
                    0,
                  ),
                  child: _details(
                    context,
                    current,
                    color,
                    category?.statusNames,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _details(
    BuildContext context,
    Item item,
    CategoryColor? color,
    List<String>? statusNames,
  ) {
    final ink = color?.inkOnPage(context) ?? AppColors.of(context).textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.xl,
      children: [
        ItemStatusPicker(
          selected: item.status,
          names: statusNames,
          onSelected: (status) => _setStatus(context, item, status),
          color: ink,
          onColor: AppColors.of(context).surface,
        ),
        if (item.status == ItemStatus.done)
          ItemReviewSection(
            item: item,
            ink: ink,
            color: color,
            statusNames: statusNames,
          ),
        if (item.description case final description?)
          _section(context, 'Descrição', description, ink),
        if (item.link case final link?)
          _action(
            context,
            icon: LucideIcons.externalLink,
            label: 'Abrir ${ItemLink.siteOf(link)}',
            ink: ink,
            onPressed: () => _openLink(context, link),
          ),
        if (item.notes case final notes?)
          _section(context, 'Observações', notes, ink)
        else
          _action(
            context,
            icon: LucideIcons.plus,
            label: 'Adicionar observações',
            ink: ink,
            onPressed: () => ItemFormPage.edit(context, item),
          ),
        ItemCollectionsSection(
          item: item,
          ink: ink,
          onDelete: () => _delete(context, item),
        ),
      ],
    );
  }

  Widget _action(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color ink,
    required VoidCallback onPressed,
  }) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: ink,
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, AppSizes.touchTarget),
          textStyle: Theme.of(
            context,
          ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
        ),
        icon: Icon(icon, size: 20),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }

  Widget _section(BuildContext context, String title, String text, Color ink) {
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: texts.titleSmall!.copyWith(
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
        Text(
          text,
          style: texts.titleMedium!.copyWith(
            fontWeight: FontWeight.w400,
            color: ink.withValues(alpha: .88),
          ),
        ),
      ],
    );
  }
}

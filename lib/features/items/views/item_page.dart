import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/collections/views/widgets/item_collections_section.dart';
import 'package:trovero/features/home/views/home_bottom_bar.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_link.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/items/views/widgets/item_card.dart';
import 'package:trovero/features/items/views/widgets/item_progress_section.dart';
import 'package:trovero/features/items/views/widgets/item_review_section.dart';
import 'package:trovero/features/items/views/widgets/item_review_sheet.dart';
import 'package:trovero/features/items/views/widgets/item_status_picker.dart';
import 'package:trovero/features/photos/views/photo_picker.dart';
import 'package:trovero/features/share/views/share_card_page.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';
import 'package:trovero/shared/widgets/app_header.dart';
import 'package:trovero/shared/widgets/app_options_sheet.dart';
import 'package:trovero/shared/widgets/app_notice.dart';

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

    if (items.asksReview &&
        status == ItemStatus.done &&
        item.status != status) {
      await ItemReviewSheet.show(context, items.byId(item.id) ?? item);
    }
    if (showHint && context.mounted) {
      _showTip(context, context.l10n.statusShortcutTip);
    }
  }

  Future<void> _setWanted(BuildContext context, Item item, bool value) async {
    final items = context.read<ItemsController>();
    final showHint = await items.setWantedFromDetails(item, value);
    if (showHint && context.mounted) {
      _showTip(context, context.l10n.wantedShortcutTip);
    }
  }

  void _showTip(BuildContext context, String message) => AppNotice.show(
    ScaffoldMessenger.of(context),
    icon: LucideIcons.lightbulb,
    message: message,
    duration: const Duration(seconds: 6),
  );

  /// Sem confirmação: em vez dela, dá para desfazer.
  Future<void> _delete(BuildContext context, Item item) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final deleting = context.read<ItemsController>().delete(item);
    AppBandHero.skip(() => Navigator.pop(context));

    final undo = await deleting;
    AppNotice.show(
      messenger,
      icon: LucideIcons.trash2,
      message: l10n.itemDeleted(item.name),
      actionLabel: l10n.undo,
      onAction: undo,
    );
  }

  void _share(BuildContext context, Item item, Category? category) {
    final ShareCard card = (
      build: (format) =>
          ItemCard(item: item, category: category, format: format),
      photoCount: 1,
      hasComment: item.reviewComment != null,
    );
    context.read<UsageLog>().log(UsageEvent.cardOpened, {
      'card': ShareCardKind.item,
    });
    Navigator.pushNamed(context, ShareCardPage.route, arguments: card);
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
    final failed = context.l10n.openLinkFailed;
    if (await ItemLink.open(link)) return;
    AppNotice.show(messenger, icon: LucideIcons.unlink, message: failed);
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
                AppBandHero.header(
                  id: current.id,
                  child: AppHeader(
                    title: current.name,
                    subtitle:
                        category?.name ??
                        current.withoutCategoryLabelIn(context.l10n),
                    isLoose: category == null,
                    color: color,
                    style: AppHeaderStyle.hero,
                    photo: current.photo,
                    menu: [
                      AppSheetOption(
                        icon: LucideIcons.share2,
                        label: context.l10n.share,
                        value: () => _share(context, current, category),
                      ),
                      AppSheetOption(
                        icon: LucideIcons.image,
                        label: current.photo == null
                            ? context.l10n.usePhoto
                            : context.l10n.changePhoto,
                        value: () => _changePhoto(context, current, color),
                      ),
                      AppSheetOption(
                        icon: LucideIcons.pencil,
                        label: context.l10n.editItem,
                        value: () => ItemFormPage.edit(context, current),
                      ),
                      AppSheetOption(
                        icon: LucideIcons.trash2,
                        label: context.l10n.deleteItem,
                        isDestructive: true,
                        value: () => _delete(context, current),
                      ),
                    ],
                  ),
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
                  child: _details(context, current, color, category),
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
    Category? category,
  ) {
    final statusNames = category?.statusNames;
    final ink = color?.inkOnPage(context) ?? AppColors.of(context).textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.xl,
      children: [
        ItemStatusPicker(
          selected: item.status,
          names: statusNames,
          onSelected: (status) => _setStatus(context, item, status),
          isWanted: item.isWanted,
          onWantedChanged: (value) => _setWanted(context, item, value),
          color: ink,
          onColor: AppColors.of(context).surface,
        ),
        if (item.status == ItemStatus.enjoying &&
            (category?.tracksProgress ?? false))
          ItemProgressSection(item: item, ink: ink),
        if (item.status == ItemStatus.done)
          ItemReviewSection(
            item: item,
            ink: ink,
            color: color,
            statusNames: statusNames,
          ),
        if (item.description case final description?)
          _section(context, context.l10n.description, description, ink),
        if (item.link case final link?)
          _action(
            context,
            icon: LucideIcons.externalLink,
            label: context.l10n.openLink(ItemLink.siteOf(link)),
            ink: ink,
            onPressed: () => _openLink(context, link),
          ),
        if (item.notes case final notes?)
          _section(context, context.l10n.notes, notes, ink)
        else
          _action(
            context,
            icon: LucideIcons.plus,
            label: context.l10n.addNotes,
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

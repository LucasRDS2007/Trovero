import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/controllers/add_items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/item_form_page.dart';
import 'package:trovero/features/items/views/widgets/item_tile.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';
import 'package:trovero/shared/widgets/app_search_field.dart';

/// Tela de adicionar a uma coleção itens já cadastrados ou um novo.
class AddItemsPage extends StatelessWidget {
  const AddItemsPage({super.key});

  static const String route = '/add-items';

  Future<void> _save(BuildContext context) async {
    final saved = await context.read<AddItemsController>().save();
    if (saved && context.mounted) Navigator.pop(context);
  }

  /// O item novo já entra na coleção. Só continua aqui quem estava escolhendo
  /// outros.
  Future<void> _create(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final controller = context.read<AddItemsController>();
    final created = await ItemFormPage.create(
      context,
      collection: controller.collection,
    );
    if (created && controller.selectedCount == 0 && context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AddItemsController>();
    final results = controller.results;
    const margin = EdgeInsets.symmetric(horizontal: AppSizes.xl);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              // Rola tudo junto: com o teclado aberto, sobra pouco espaço.
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(child: _header(context, controller)),
                  if (results.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.all(AppSizes.xl),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          controller.hasAvailable
                              ? 'Nada encontrado. Tente outra palavra.'
                              : 'Não há outros itens para adicionar.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: margin,
                      sliver: SliverList.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) =>
                            _tile(context, controller, results[index]),
                      ),
                    ),
                ],
              ),
            ),
            _button(context, controller.selectedCount),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AddItemsController controller) {
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSizes.xl, AppSizes.sm, AppSizes.xl, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.md,
        children: [
          Transform.translate(
            // Alinha o ícone, e não a área de toque, com os campos.
            offset: const Offset(-AppSizes.md, 0),
            child: Row(
              spacing: 4,
              children: [
                AppIconButton(
                  icon: LucideIcons.x,
                  tooltip: 'Fechar',
                  onPressed: () => Navigator.maybePop(context),
                ),
                Expanded(
                  child: AppFittedTitle(
                    'Adicionar a ${controller.collection.name}',
                    style: Theme.of(context).textTheme.headlineSmall!,
                    minFontSize: 20,
                  ),
                ),
              ],
            ),
          ),
          AppSearchField(
            controller: controller.query,
            hint: 'Buscar nos seus itens',
          ),
          _createTile(context),
        ],
      ),
    );
  }

  Widget _createTile(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: () => _create(context),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colors.border.withValues(alpha: .5)),
            ),
          ),
          child: Row(
            spacing: 14,
            children: [
              CircleAvatar(
                radius: ItemTile.avatarSize / 2,
                backgroundColor: colors.secondary,
                foregroundColor: colors.onSecondary,
                child: const Icon(LucideIcons.plus, size: 25),
              ),
              Expanded(
                child: Text(
                  'Criar um item novo',
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, AddItemsController controller, Item item) {
    return ItemTile(
      item: item,
      category: context
          .watch<CategoriesController>()
          .byId(item.categoryId)
          ?.category,
      isSelected: controller.isSelected(item),
      onTap: () => controller.toggle(item),
    );
  }

  Widget _button(BuildContext context, int count) {
    return Container(
      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
      padding: EdgeInsets.fromLTRB(
        AppSizes.xl,
        AppSizes.sm,
        AppSizes.xl,
        MediaQuery.paddingOf(context).bottom + AppSizes.md,
      ),
      child: AppButton(
        label: switch (count) {
          0 => 'Escolha os itens',
          1 => 'Adicionar 1 item',
          _ => 'Adicionar $count itens',
        },
        onPressed: count == 0 ? null : () => _save(context),
      ),
    );
  }
}

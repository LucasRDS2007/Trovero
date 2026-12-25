import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/controllers/item_form_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_category_picker.dart';
import 'package:trovero/features/items/views/widgets/item_review_sheet.dart';
import 'package:trovero/features/items/views/widgets/item_status_picker.dart';
import 'package:trovero/features/items/views/widgets/item_wanted_chip.dart';
import 'package:trovero/features/photos/views/photo_picker.dart';
import 'package:trovero/features/share/models/shared_content.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_form_page.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Tela de criar ou editar um item.
class ItemFormPage extends StatelessWidget {
  const ItemFormPage({super.key});

  static const String route = '/item-form';
  static const double _photoButtonSize = 52;

  /// Abre para um item novo, com a categoria já escolhida, para entrar em uma
  /// [collection] ou com o que outro app compartilhou. Retorna `true` se ele foi
  /// criado.
  static Future<bool> create(
    BuildContext context, {
    String? categoryId,
    ItemCollection? collection,
    SharedContent? shared,
  }) async {
    final saved = await Navigator.pushNamed(
      context,
      route,
      arguments: (
        item: null,
        categoryId: categoryId,
        collection: collection,
        shared: shared,
      ),
    );
    return saved == true;
  }

  static void edit(BuildContext context, Item item) => Navigator.pushNamed(
    context,
    route,
    arguments: (item: item, categoryId: null, collection: null, shared: null),
  );

  Future<void> _save(BuildContext context) async {
    final controller = context.read<ItemFormController>();
    final navigator = Navigator.of(context);
    if (!await controller.save() || !context.mounted) return;

    final newlyDone = controller.newlyDone;
    navigator.pop(true);
    if (newlyDone != null && navigator.mounted) {
      await ItemReviewSheet.show(navigator.context, newlyDone);
    }
  }

  /// Cria uma categoria sem perder o que já foi preenchido.
  Future<void> _createCategory(BuildContext context) async {
    final controller = context.read<ItemFormController>();
    final created = await Navigator.pushNamed(context, CategoryFormPage.route);
    if (created is Category && context.mounted) {
      controller.selectCategory(created.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ItemFormController>();
    final categories = context.watch<CategoriesController>();

    return AppFormPage(
      title: switch (controller.collection) {
        _ when controller.isEditing => context.l10n.editItem,
        null => context.l10n.newItem,
        final collection => context.l10n.newItemIn(collection.name),
      },
      submitLabel: context.l10n.saveItem,
      onSubmit: () => _save(context),
      preview: _preview(
        context,
        controller,
        categories.byId(controller.categoryId)?.category,
      ),
      child: Form(
        key: controller.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.lg,
          children: [
            AppTextField(
              label: context.l10n.nameLabel,
              hint: context.l10n.itemNameHint,
              controller: controller.name,
              validator: (value) =>
                  controller.validateName(context.l10n, value),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
            ),
            ItemCategoryPicker(
              categories: [for (final s in categories.summaries) s.category],
              selectedId: controller.categoryId,
              onSelected: controller.selectCategory,
              onCreate: () => _createCategory(context),
              withoutCategoryLabel: controller.withoutCategoryLabelIn(
                context.l10n,
              ),
              error: controller.isMissingCategory
                  ? context.l10n.categoryRequired
                  : null,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSizes.sm,
              children: [
                Text(
                  context.l10n.statusTitle,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
                ),
                ItemStatusPicker(
                  selected: controller.status,
                  names: categories
                      .byId(controller.categoryId)
                      ?.category
                      .statusNames,
                  onSelected: controller.selectStatus,
                ),
                if (controller.status == ItemStatus.onList)
                  ItemWantedChip(
                    isOn: controller.isWanted,
                    onChanged: controller.setWanted,
                  ),
              ],
            ),
            AppTextField(
              label: context.l10n.descriptionOptional,
              hint: context.l10n.itemDescriptionHint,
              controller: controller.description,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 5,
            ),
            AppTextField(
              label: context.l10n.linkOptional,
              hint: context.l10n.linkHint,
              controller: controller.link,
              validator: (value) =>
                  controller.validateLink(context.l10n, value),
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
            ),
            // Em um item novo, fica para depois, nos detalhes.
            if (controller.isEditing)
              AppTextField(
                label: context.l10n.notesOptional,
                hint: context.l10n.notesHint,
                controller: controller.notes,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 5,
              ),
          ],
        ),
      ),
    );
  }

  /// Como a faixa do item vai ficar, com o botão de foto.
  Widget _preview(
    BuildContext context,
    ItemFormController controller,
    Category? category,
  ) {
    final texts = Theme.of(context).textTheme;
    final color = category == null
        ? null
        : CategoryColor.fromKey(category.colorKey);
    // Enquanto falta escolher a categoria, usa a cor da marca.
    final (:base, facet: _, :ink) = color == null && !controller.canSkipCategory
        ? CategoryColor.brandBand(context)
        : CategoryColor.bandOf(context, color);
    final name = controller.name.text.trim();

    final photo = controller.photo;

    return Stack(
      alignment: Alignment.centerRight,
      children: [
        AppBand(
          color: base,
          photo: photo,
          minHeight: 142,
          closed: true,
          child: Padding(
            // Sem foto, o botão fica ao lado do texto.
            padding: EdgeInsets.only(
              right: photo == null ? _photoButtonSize + 14 : 0,
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  AppFittedTitle(
                    name.isEmpty ? context.l10n.itemNamePreview : name,
                    style: texts.headlineLarge!.copyWith(
                      fontSize: 34,
                      color: ink,
                    ),
                    maxLines: photo == null ? 1 : 2,
                  ),
                  Text(
                    controller.isFillingFromLink
                        ? context.l10n.fetchingLink
                        : category?.name ??
                              controller.withoutCategoryLabelIn(context.l10n) ??
                              context.l10n.withoutCategory,
                    style: texts.labelMedium!.copyWith(color: ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSizes.xl),
          child: IconButton(
            onPressed: () => PhotoPicker.show(
              context,
              current: photo,
              name: name.isEmpty ? context.l10n.itemNamePreview : name,
              color: color,
              onChanged: controller.selectPhoto,
            ),
            tooltip: photo == null
                ? context.l10n.usePhoto
                : context.l10n.changePhoto,
            icon: controller.isFillingFromLink
                ? SizedBox.square(
                    dimension: 23,
                    child: CircularProgressIndicator(
                      color: ink,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Icon(LucideIcons.image, size: 23),
            color: ink,
            style: IconButton.styleFrom(
              backgroundColor: photo == null ? null : base,
              fixedSize: const Size.square(_photoButtonSize),
              side: BorderSide(color: ink, width: AppSizes.borderWidth),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/categories/models/category.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/collections/models/item_collection.dart';
import 'package:trovero/features/items/controllers/item_form_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/widgets/item_category_picker.dart';
import 'package:trovero/features/items/views/widgets/item_review_sheet.dart';
import 'package:trovero/features/items/views/widgets/item_status_picker.dart';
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
        _ when controller.isEditing => 'Editar item',
        null => 'Novo item',
        final collection => 'Novo item em ${collection.name}',
      },
      submitLabel: 'Salvar item',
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
              label: 'Nome',
              hint: 'O que você quer descobrir?',
              controller: controller.name,
              validator: controller.validateName,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
            ),
            ItemCategoryPicker(
              categories: [for (final s in categories.summaries) s.category],
              selectedId: controller.categoryId,
              onSelected: controller.selectCategory,
              onCreate: () => _createCategory(context),
              withoutCategoryLabel: controller.withoutCategoryLabel,
              error: controller.categoryError,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSizes.sm,
              children: [
                Text(
                  'Status',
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
              ],
            ),
            AppTextField(
              label: 'Descrição (opcional)',
              hint: 'Quem indicou, por que quer ver',
              controller: controller.description,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 5,
            ),
            AppTextField(
              label: 'Link (opcional)',
              hint: 'Trailer, loja, receita',
              controller: controller.link,
              validator: controller.validateLink,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
            ),
            // Em um item novo, fica para depois, nos detalhes.
            if (controller.isEditing)
              AppTextField(
                label: 'Observações (opcional)',
                hint: 'O que você não quer esquecer',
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
                    name.isEmpty ? 'Nome do item' : name,
                    style: texts.headlineLarge!.copyWith(
                      fontSize: 34,
                      color: ink,
                    ),
                    maxLines: photo == null ? 1 : 2,
                  ),
                  Text(
                    controller.isFillingFromLink
                        ? 'Buscando título e foto...'
                        : category?.name ??
                              controller.withoutCategoryLabel ??
                              'Sem categoria',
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
              name: name.isEmpty ? 'Nome do item' : name,
              color: color,
              onChanged: controller.selectPhoto,
            ),
            tooltip: photo == null ? 'Usar foto' : 'Mudar foto',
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

import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/controllers/collection_form_controller.dart';
import 'package:trovero/features/photos/views/photo_picker.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';

import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_content.dart';
import 'package:trovero/shared/widgets/app_form_page.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Tela de criar ou editar uma coleção. Ao salvar, fecha devolvendo a coleção.
class CollectionFormPage extends StatelessWidget {
  const CollectionFormPage({super.key});

  static const String route = '/collection-form';

  Future<void> _save(BuildContext context) async {
    final collection = await context.read<CollectionFormController>().save();
    if (collection != null && context.mounted) {
      Navigator.pop(context, collection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CollectionFormController>();

    return AppFormPage(
      title: controller.isEditing
          ? context.l10n.editCollection
          : context.l10n.newCollection,
      submitLabel: controller.isEditing
          ? context.l10n.save
          : context.l10n.createCollection,
      onSubmit: () => _save(context),
      preview: _preview(context, controller),
      child: Form(
        key: controller.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.lg,
          children: [
            AppTextField(
              label: context.l10n.nameLabel,
              hint: context.l10n.collectionNameHint,
              controller: controller.name,
              validator: (value) =>
                  controller.validateName(context.l10n, value),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
            ),
            AppTextField(
              label: context.l10n.descriptionOptional,
              hint: context.l10n.collectionDescriptionHint,
              controller: controller.description,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              maxLength: 120,
            ),
          ],
        ),
      ),
    );
  }

  /// Como a faixa da coleção vai ficar, com o botão da capa.
  Widget _preview(BuildContext context, CollectionFormController controller) {
    final mainColors = controller.mainColors(
      context.watch<CategoriesController>().colorOf,
    );
    final colors = CategoryColor.mainBandOf(context, mainColors);
    final photo = controller.photo;
    final hasCover = photo != null || mainColors.length > 1;
    final name = controller.name.text.trim();
    final title = name.isEmpty ? context.l10n.collectionNamePreview : name;

    return Stack(
      alignment: Alignment.centerRight,
      children: [
        AppBand(
          color: colors.base,
          facetColor: colors.facet,
          photo: photo,
          coverColors: CategoryColor.coverOf(
            context,
            mainColors,
            hasPhoto: photo != null,
          ),
          minHeight: AppBand.photoHeight,
          closed: true,
          child: Padding(
            // Sem capa, o botão fica ao lado do texto.
            padding: EdgeInsets.only(
              right: hasCover ? 0 : AppSizes.touchTarget + AppSizes.md,
            ),
            child: ExcludeSemantics(
              child: AppBandContent(
                icon: LucideIcons.layers,
                title: title,
                subtitle: context.l10n.itemCount(controller.itemCount),
                ink: colors.ink,
                titleLines: 2,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSizes.xl),
          child: AppIconButton(
            icon: LucideIcons.image,
            tooltip: photo == null
                ? context.l10n.useCover
                : context.l10n.changeCover,
            color: colors.ink,
            background: colors.base,
            onPressed: () => PhotoPicker.show(
              context,
              current: photo,
              name: title,
              color: mainColors.firstOrNull,
              onChanged: controller.selectPhoto,
            ),
          ),
        ),
      ],
    );
  }
}

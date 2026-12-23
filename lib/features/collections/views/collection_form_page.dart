import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/collections/controllers/collection_form_controller.dart';
import 'package:trovero/features/photos/views/photo_picker.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/utils.dart';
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
      title: controller.isEditing ? 'Editar coleção' : 'Nova coleção',
      submitLabel: controller.isEditing ? 'Salvar' : 'Criar coleção',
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
              label: 'Nome',
              hint: 'Férias, noite com a galera',
              controller: controller.name,
              validator: controller.validateName,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
            ),
            AppTextField(
              label: 'Descrição (opcional)',
              hint: 'Para que serve esta coleção',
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
    final title = name.isEmpty ? 'Nome da coleção' : name;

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
                subtitle: Utils.contarItens(controller.itemCount),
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
            tooltip: photo == null ? 'Usar foto na capa' : 'Mudar capa',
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

import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/category_form_controller.dart';
import 'package:trovero/features/categories/views/widgets/category_color_picker.dart';
import 'package:trovero/features/categories/views/widgets/category_icon_picker.dart';
import 'package:trovero/features/categories/views/widgets/category_status_fields.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_form_page.dart';
import 'package:trovero/shared/widgets/app_switch_tile.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Tela de criar ou editar uma categoria. Ao salvar, fecha devolvendo a
/// categoria.
class CategoryFormPage extends StatelessWidget {
  const CategoryFormPage({super.key});

  static const String route = '/category-form';

  Future<void> _save(BuildContext context) async {
    final category = await context.read<CategoryFormController>().save(
      context.l10n,
    );
    if (category != null && context.mounted) Navigator.pop(context, category);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CategoryFormController>();

    return AppFormPage(
      title: controller.isEditing
          ? context.l10n.editCategory
          : context.l10n.newCategory,
      submitLabel: controller.isEditing
          ? context.l10n.save
          : context.l10n.createCategory,
      onSubmit: () => _save(context),
      preview: _preview(context, controller),
      child: Form(
        key: controller.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.xl,
          children: [
            AppTextField(
              label: context.l10n.nameLabel,
              hint: context.l10n.categoryNameHint,
              controller: controller.name,
              validator: (value) =>
                  controller.validateName(context.l10n, value),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
            ),
            CategoryIconPicker(
              selected: controller.icon,
              onSelected: controller.selectIcon,
            ),
            CategoryColorPicker(
              selected: controller.color,
              onSelected: controller.selectColor,
            ),
            AppSwitchTile(
              label: context.l10n.tracksProgress,
              help: context.l10n.tracksProgressHelp,
              value: controller.tracksProgress,
              onChanged: controller.setTracksProgress,
            ),
            CategoryStatusFields(
              controllers: controller.statusNames,
              validator: (status) =>
                  controller.validateStatusName(context.l10n, status),
            ),
          ],
        ),
      ),
    );
  }

  /// Como a faixa da categoria vai ficar.
  Widget _preview(BuildContext context, CategoryFormController controller) {
    final name = controller.name.text.trim();
    final ink = controller.color.ink;

    return ExcludeSemantics(
      child: AppBand(
        color: controller.color.base,
        minHeight: 142,
        closed: true,
        child: Row(
          spacing: 14,
          children: [
            Icon(controller.icon.data, size: 34, color: ink),
            Expanded(
              child: AppFittedTitle(
                name.isEmpty ? context.l10n.categoryNamePreview : name,
                style: Theme.of(
                  context,
                ).textTheme.headlineLarge!.copyWith(color: ink),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

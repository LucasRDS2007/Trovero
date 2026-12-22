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
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Tela de criar ou editar uma categoria. Ao salvar, fecha devolvendo a
/// categoria.
class CategoryFormPage extends StatelessWidget {
  const CategoryFormPage({super.key});

  static const String route = '/category-form';

  Future<void> _save(BuildContext context) async {
    final category = await context.read<CategoryFormController>().save();
    if (category != null && context.mounted) Navigator.pop(context, category);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CategoryFormController>();

    return AppFormPage(
      title: controller.isEditing ? 'Editar categoria' : 'Nova categoria',
      submitLabel: controller.isEditing ? 'Salvar' : 'Criar categoria',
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
              label: 'Nome',
              hint: 'Dê um nome',
              controller: controller.name,
              validator: controller.validateName,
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
            CategoryStatusFields(
              controllers: controller.statusNames,
              validator: controller.validateStatusName,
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
                name.isEmpty ? 'Nome' : name,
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

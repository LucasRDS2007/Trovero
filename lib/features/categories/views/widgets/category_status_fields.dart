import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Nomes que os três status têm nesta categoria. Vazio, vale o padrão.
class CategoryStatusFields extends StatelessWidget {
  const CategoryStatusFields({
    super.key,
    required this.controllers,
    required this.validator,
  });

  /// Um para cada `ItemStatus.defaults`.
  final List<TextEditingController> controllers;
  final String? Function(ItemStatus status) validator;

  /// Cabe na escolha de status e nas listas.
  static const int _maxLength = 20;

  static String _labelOf(ItemStatus status) => switch (status) {
    ItemStatus.enjoying => 'Durante',
    ItemStatus.done => 'Depois de terminar',
    _ => 'Antes de começar',
  };

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.sm,
      children: [
        Text(
          'Status (opcional)',
          style: texts.titleSmall!.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(
          'Dê outros nomes aos status desta categoria. Por exemplo: Quero ler, '
          'Lendo e Lido.',
          style: texts.bodySmall,
        ),
        for (final (index, status) in ItemStatus.defaults.indexed)
          Row(
            spacing: AppSizes.md,
            children: [
              ItemStatusIcon(
                status: status,
                color: AppColors.of(context).textPrimary,
                size: 24,
              ),
              Expanded(
                child: AppTextField(
                  label: _labelOf(status),
                  hint: status.name,
                  controller: controllers[index],
                  validator: (_) => validator(status),
                  maxLength: _maxLength,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: status == ItemStatus.done
                      ? TextInputAction.done
                      : TextInputAction.next,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

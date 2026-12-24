import 'package:trovero/l10n/l10n.dart';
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

  static String _labelOf(AppLocalizations l10n, ItemStatus status) =>
      switch (status) {
        ItemStatus.enjoying => l10n.statusNameDuring,
        ItemStatus.done => l10n.statusNameAfter,
        _ => l10n.statusNameBefore,
      };

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.sm,
      children: [
        Text(
          context.l10n.statusNamesTitle,
          style: texts.titleSmall!.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(context.l10n.statusNamesHelp, style: texts.bodySmall),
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
                  label: _labelOf(context.l10n, status),
                  hint: status.defaultNameIn(context.l10n),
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

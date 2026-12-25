import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_options_sheet.dart';

/// Preferência em uma linha: mostra só a escolha atual, e tocar abre as opções.
class AppChoiceTile<T> extends StatelessWidget {
  const AppChoiceTile({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<({T value, IconData icon, String label})> options;
  final T selected;
  final ValueChanged<T> onSelected;

  Future<void> _choose(BuildContext context) async {
    // Pela posição, porque `null` pode ser uma das opções.
    final index = await AppOptionsSheet.show<int>(
      context,
      title: label,
      options: [
        for (final (index, option) in options.indexed)
          AppSheetOption(
            value: index,
            icon: option.icon,
            label: option.label,
            isSelected: option.value == selected,
          ),
      ],
    );
    if (index != null) onSelected(options[index].value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;
    final current = options.firstWhere(
      (option) => option.value == selected,
      orElse: () => options.first,
    );

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => _choose(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.buttonHeight),
            child: Row(
              spacing: AppSizes.md,
              children: [
                Icon(current.icon, color: colors.textSecondary),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: AppSizes.md,
                    children: [
                      Flexible(child: Text(label, style: texts.titleMedium)),
                      Flexible(
                        child: Text(
                          current.label,
                          style: texts.bodyMedium,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  LucideIcons.chevronRight,
                  size: 20,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

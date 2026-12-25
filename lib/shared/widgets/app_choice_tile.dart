import 'package:flutter/material.dart';
import 'package:trovero/shared/widgets/app_link_tile.dart';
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
    final current = options.firstWhere(
      (option) => option.value == selected,
      orElse: () => options.first,
    );

    return AppLinkTile(
      icon: current.icon,
      label: label,
      value: current.label,
      onTap: () => _choose(context),
    );
  }
}

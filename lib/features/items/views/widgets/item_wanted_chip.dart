import 'package:flutter/material.dart';
import 'package:trovero/features/items/views/widgets/item_wanted_icon.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_chip.dart';

/// Liga e desliga o Quero muito, nos detalhes e no formulário.
class ItemWantedChip extends StatelessWidget {
  const ItemWantedChip({
    super.key,
    required this.isOn,
    required this.onChanged,
    this.color,
  });

  final bool isOn;
  final ValueChanged<bool> onChanged;

  /// Cor da categoria, se houver.
  final CategoryColor? color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: AppChip(
        label: context.l10n.wanted,
        icon: (_, size) => ItemWantedIcon(size: size + 4, isOn: isOn),
        isSelected: isOn,
        color: color,
        onTap: () => onChanged(!isOn),
      ),
    );
  }
}

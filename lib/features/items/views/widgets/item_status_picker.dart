import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/shared/widgets/app_segmented_picker.dart';

/// Escolha do status de um item.
class ItemStatusPicker extends StatelessWidget {
  const ItemStatusPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.names,
    this.color,
    this.onColor,
  });

  final ItemStatus selected;
  final ValueChanged<ItemStatus> onSelected;

  /// Nomes dos status na categoria (ver [ItemStatus.nameIn]).
  final List<String>? names;

  /// Cores da opção escolhida (ver [AppSegmentedPicker]).
  final Color? color;
  final Color? onColor;

  @override
  Widget build(BuildContext context) {
    return AppSegmentedPicker(
      selected: selected,
      onSelected: onSelected,
      color: color,
      onColor: onColor,
      options: [
        for (final status in ItemStatus.defaults)
          (
            value: status,
            label: status.nameIn(context.l10n, names),
            icon: (color, size) =>
                ItemStatusIcon(status: status, color: color, size: size),
          ),
      ],
    );
  }
}

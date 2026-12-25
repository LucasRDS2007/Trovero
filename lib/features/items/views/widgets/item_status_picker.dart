import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/features/items/views/widgets/item_wanted_icon.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_segmented_picker.dart';

/// Escolha do status de um item. Com Na lista, a caixa cresce e mostra o Quero muito,
/// que só vale para ele.
class ItemStatusPicker extends StatelessWidget {
  const ItemStatusPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.isWanted,
    required this.onWantedChanged,
    this.names,
    this.color,
    this.onColor,
  });

  final ItemStatus selected;
  final ValueChanged<ItemStatus> onSelected;
  final bool isWanted;
  final ValueChanged<bool> onWantedChanged;

  /// Nomes dos status na categoria (ver [ItemStatus.nameIn]).
  final List<String>? names;

  /// Cores da opção escolhida (ver [AppSegmentedPicker]).
  final Color? color;
  final Color? onColor;

  static const double _radius = 28;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.of(context).surface,
      borderRadius: BorderRadius.circular(_radius),
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _statuses(context),
            if (selected == ItemStatus.onList) _wanted(context),
          ],
        ),
      ),
    );
  }

  Widget _statuses(BuildContext context) {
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

  Widget _wanted(BuildContext context) {
    final colors = AppColors.of(context);
    final color = this.color ?? colors.primary;

    return MergeSemantics(
      child: InkWell(
        onTap: () => onWantedChanged(!isWanted),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.lg,
            AppSizes.xs,
            AppSizes.md,
            AppSizes.sm,
          ),
          child: Row(
            spacing: AppSizes.md,
            children: [
              ItemWantedIcon(size: 26, isOn: isWanted),
              Expanded(
                child: Text(
                  context.l10n.wanted,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: this.color ?? colors.textPrimary,
                  ),
                ),
              ),
              Switch(
                value: isWanted,
                onChanged: onWantedChanged,
                activeTrackColor: color,
                activeThumbColor: onColor ?? colors.onPrimary,
                inactiveTrackColor: colors.surface,
                inactiveThumbColor: colors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/widgets/item_wanted_icon.dart';
import 'package:trovero/l10n/l10n.dart';

/// O anel ao lado do nome, nas listas. Cresce ao ser marcado e some ao desmarcar.
class ItemWantedMark extends StatelessWidget {
  const ItemWantedMark({super.key, required this.item, this.size = 26});

  final Item item;
  final double size;

  static const double _gap = 8;
  static const Duration _duration = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : _duration,
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        axis: Axis.horizontal,
        child: ScaleTransition(scale: animation, child: child),
      ),
      child: item.isMostWanted
          ? Semantics(
              label: context.l10n.wanted,
              child: Padding(
                padding: const EdgeInsets.only(left: _gap),
                child: ItemWantedIcon(size: size),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

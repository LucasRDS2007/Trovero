import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_reaction_icon.dart';
import 'package:trovero/features/items/views/widgets/item_status_area.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Pedra do status que abre a meia-lua com um toque. Fica dentro de uma
/// [ItemStatusArea].
class ItemStatusButton extends StatelessWidget {
  const ItemStatusButton({
    super.key,
    required this.status,
    required this.color,
    this.names,
    this.nameStyle,
    this.reaction,
  });

  final ItemStatus status;
  final Color color;

  /// Nomes dos status na categoria (ver [ItemStatus.nameIn]).
  final List<String>? names;

  /// Mostra o nome ao lado da pedra. Sem ele, só a pedra.
  final TextStyle? nameStyle;

  /// Em item concluído, a pedra dela entra no lugar da pedra do status.
  final ItemReaction? reaction;

  /// Altura do botão, já com a folga para o toque.
  static const double height = AppSizes.touchTarget;

  /// Fundo redondo que mostra que a pedra pode ser tocada.
  static const double _circle = 36;

  void _open(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    // Sobre a pedra, que fica no começo do botão.
    final stone = nameStyle == null
        ? box.size.center(Offset.zero)
        : Offset(_circle / 2, box.size.height / 2);
    ItemStatusArea.maybeOf(context)?.open(box.localToGlobal(stone));
  }

  @override
  Widget build(BuildContext context) {
    final name = status.nameIn(context.l10n, names);
    // Em faixa clara, a pedra da reação só se destaca sobre um fundo cheio.
    final isFilled =
        reaction != null &&
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark;

    return Semantics(
      container: true,
      button: true,
      label: [
        context.l10n.statusSemantics(name),
        ?reaction?.labelIn(context.l10n),
      ].join(', '),
      onTapHint: context.l10n.changeStatusHint,
      onTap: () => _open(context),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _open(context),
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSizes.touchTarget,
            minHeight: height,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: nameStyle == null
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            spacing: 8,
            children: [
              Container(
                width: _circle,
                height: _circle,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isFilled ? color : color.withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: reaction == null
                    ? ItemStatusIcon(status: status, color: color)
                    : ItemReactionIcon(
                        reaction: reaction!,
                        color: isFilled ? AppColors.light.surface : color,
                        size: 24,
                      ),
              ),
              if (nameStyle != null)
                Flexible(
                  child: Text(
                    name,
                    style: nameStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

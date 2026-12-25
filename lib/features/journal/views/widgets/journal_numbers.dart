import 'package:flutter/material.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_facets.dart';

/// Os três números do ano, cada um em uma face de uma faixa.
class JournalNumbers extends StatelessWidget {
  const JournalNumbers({
    super.key,
    required this.color,
    required this.saved,
    required this.enjoying,
    required this.done,
  });

  final CategoryColor? color;
  final int saved;
  final int enjoying;
  final int done;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final panel = CategoryColor.panelOf(context, color);
    final main = color == null
        ? CategoryColor.brandBand(context)
        : CategoryColor.bandOf(context, color);

    return ClipPath(
      clipper: const _NumbersClipper(),
      child: Stack(
        children: [
          Positioned.fill(
            child: AppFacets([panel.base, panel.facet, main.base]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppBand.slant + 8),
            child: Row(
              children: [
                _number(context, saved, l10n.journalSaved(saved), panel.ink),
                _number(context, enjoying, l10n.journalEnjoying, panel.ink),
                _number(context, done, l10n.journalDone(done), main.ink),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _number(BuildContext context, int value, String label, Color ink) {
    final texts = Theme.of(context).textTheme;
    return Expanded(
      child: MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
          child: Column(
            children: [
              FittedBox(
                child: Text(
                  '$value',
                  style: texts.displayMedium!.copyWith(color: ink),
                ),
              ),
              FittedBox(
                child: Text(
                  label,
                  style: texts.titleSmall!.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumbersClipper extends CustomClipper<Path> {
  const _NumbersClipper();

  @override
  Path getClip(Size size) => AppBand.outline(size, 1, closed: true);

  @override
  bool shouldReclip(_NumbersClipper old) => false;
}

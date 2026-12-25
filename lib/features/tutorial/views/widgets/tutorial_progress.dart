import 'package:flutter/material.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/widgets/app_facets.dart';

/// Em que passo a pessoa está: uma faceta para cada um, acesa até o atual.
class TutorialProgress extends StatelessWidget {
  const TutorialProgress({super.key, required this.step, required this.count});

  /// A partir de zero.
  final int step;
  final int count;

  static const double _width = 26;
  static const double _height = 10;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      label: context.l10n.tutorialProgress(step + 1, count),
      child: SizedBox(
        width: _width * count,
        height: _height,
        child: AppFacets([
          for (var index = 0; index < count; index++)
            index <= step
                ? Color.lerp(
                    colors.onSecondary,
                    colors.secondary,
                    (step - index) * .1,
                  )!
                : Color.lerp(colors.secondary, colors.onSecondary, .25)!,
        ]),
      ),
    );
  }
}

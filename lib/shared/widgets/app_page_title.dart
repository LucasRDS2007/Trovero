import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';

/// Título das áreas principais do app, com ações à direita.
class AppPageTitle extends StatelessWidget {
  const AppPageTitle({super.key, required this.title, this.actions = const []});

  final String title;
  final List<Widget> actions;

  static const double _topPadding = 54;
  static const double _rowHeight = 70;

  static double _topOf(BuildContext context) => math.max(
    _topPadding,
    MediaQuery.viewPaddingOf(context).top + AppSizes.md,
  );

  static double _rowHeightOf(BuildContext context) {
    final style = Theme.of(context).textTheme.displaySmall!;
    final text = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    return math.max(_rowHeight, (text * style.height!).ceilToDouble());
  }

  /// Altura total, para quem precisa calcular o espaço que sobra na tela.
  static double heightOf(BuildContext context) =>
      _topOf(context) + _rowHeightOf(context);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: heightOf(context),
      padding: EdgeInsets.fromLTRB(
        AppSizes.xl,
        _topOf(context),
        AppSizes.sm,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: AppFittedTitle(
              title,
              style: Theme.of(context).textTheme.displaySmall!,
              maxLines: 1,
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';

/// Ícone, nome e resumo dentro de uma `AppBand`.
class AppBandContent extends StatelessWidget {
  const AppBandContent({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ink,
    this.titleLines = 1,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Cor do texto e do ícone.
  final Color ink;
  final int titleLines;

  static const double _minBandHeight = 123;
  static const double _gap = 3;

  /// Altura da faixa: a do desenho, ou mais se a fonte do celular for grande.
  static double bandHeightOf(BuildContext context, {int titleLines = 1}) {
    final texts = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    double lineHeight(TextStyle style) =>
        (scaler.scale(style.fontSize!) * style.height!).ceilToDouble();

    return math.max(
      _minBandHeight,
      AppBand.padding.vertical +
          lineHeight(texts.headlineMedium!) * titleLines +
          _gap +
          lineHeight(texts.titleSmall!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;

    return Row(
      spacing: 14,
      children: [
        Icon(icon, size: 30, color: ink),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _gap,
            children: [
              AppFittedTitle(
                title,
                style: texts.headlineMedium!.copyWith(color: ink),
                maxLines: titleLines,
                isHeader: false,
              ),
              Text(
                subtitle,
                style: texts.titleSmall!.copyWith(color: ink),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

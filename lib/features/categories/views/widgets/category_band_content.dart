import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/features/categories/models/category_summary.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';

/// Ícone, nome e resumo de uma categoria, dentro da faixa dela.
class CategoryBandContent extends StatelessWidget {
  const CategoryBandContent({super.key, required this.summary});

  final CategorySummary summary;

  static const double _minBandHeight = 123;
  static const double _gap = 3;

  /// Altura da faixa: a do desenho, ou mais se a fonte do celular for grande.
  static double bandHeightOf(BuildContext context) {
    final texts = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    double lineHeight(TextStyle style) =>
        (scaler.scale(style.fontSize!) * style.height!).ceilToDouble();

    return math.max(
      _minBandHeight,
      AppBand.padding.vertical +
          lineHeight(texts.headlineMedium!) +
          _gap +
          lineHeight(texts.titleSmall!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Theme.of(context).textTheme;
    final category = summary.category;
    final ink = CategoryColor.fromKey(category.colorKey).ink;

    return Row(
      spacing: 14,
      children: [
        Icon(CategoryIcon.fromKey(category.iconKey).data, size: 30, color: ink),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _gap,
            children: [
              AppFittedTitle(
                category.name,
                style: texts.headlineMedium!.copyWith(color: ink),
                maxLines: 1,
                isHeader: false,
              ),
              Text(
                summary.description,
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

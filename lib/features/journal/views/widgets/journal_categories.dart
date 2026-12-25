import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/journal/models/journal.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_facets.dart';

/// Quantos itens de cada categoria foram concluídos no ano, em barras lapidadas.
class JournalCategories extends StatelessWidget {
  const JournalCategories({super.key, required this.year});

  final JournalYear year;

  static const double _barHeight = 22;

  /// Quanto o corte da ponta avança.
  static const double _lean = 10;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.md,
        children: [
          for (final (:categoryId, :count) in year.categories)
            _bar(context, categoryId, count),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, String? categoryId, int count) {
    final texts = Theme.of(context).textTheme;
    final category = context
        .watch<CategoriesController>()
        .byId(categoryId)
        ?.category;
    final band = CategoryColor.bandOf(
      context,
      CategoryColor.ofCategory(category?.colorKey),
    );

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            spacing: AppSizes.md,
            children: [
              Expanded(
                child: Text(
                  category?.name ?? context.l10n.withoutCategory,
                  style: texts.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$count',
                style: texts.titleMedium!.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          FractionallySizedBox(
            widthFactor: count / year.categories.first.count,
            child: ClipPath(
              clipper: const _BarClipper(),
              child: SizedBox(
                height: _barHeight,
                child: AppFacets([band.base, band.facet]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarClipper extends CustomClipper<Path> {
  const _BarClipper();

  @override
  Path getClip(Size size) => Path()
    ..addPolygon([
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width - JournalCategories._lean, size.height),
      Offset(0, size.height),
    ], true);

  @override
  bool shouldReclip(_BarClipper old) => false;
}

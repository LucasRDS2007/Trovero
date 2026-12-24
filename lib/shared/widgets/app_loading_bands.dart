import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_band_content.dart';
import 'package:trovero/shared/widgets/app_band_list.dart';

/// Esqueleto de uma lista enquanto ela carrega: as mesmas faixas, com um brilho
/// que passa pelo lugar do ícone e dos textos.
class AppLoadingBands extends StatelessWidget {
  const AppLoadingBands({super.key, this.count = 5});

  final int count;

  static const Duration _shimmerDuration = Duration(milliseconds: 1400);

  /// Larguras diferentes, como nomes de verdade.
  static const List<double> _titleWidths = [170, 120, 200, 140];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      label: context.l10n.loading,
      liveRegion: true,
      child: Skeletonizer.zone(
        effect: _effect(context, colors),
        child: AppBandList(
          bandHeight: AppBandContent.bandHeightOf(context),
          bands: [
            for (var index = 0; index < count; index++)
              AppBandData(
                color: index.isEven ? colors.ghost : colors.ghostAlt,
                facetColor: index.isEven
                    ? colors.ghostFacet
                    : colors.ghostAltFacet,
                child: _content(_titleWidths[index % _titleWidths.length]),
              ),
          ],
        ),
      ),
    );
  }

  PaintingEffect _effect(BuildContext context, AppColors colors) {
    // Quem desligou as animações no celular vê o esqueleto parado.
    if (MediaQuery.disableAnimationsOf(context)) {
      return SolidColorEffect(color: colors.skeleton);
    }
    return ShimmerEffect.raw(
      colors: [colors.skeleton, colors.skeletonHighlight, colors.skeleton],
      stops: const [.1, .35, .6],
      begin: const Alignment(-1, -.2),
      end: const Alignment(1, .2),
      // Só o caminho visível, para não haver pausa entre um brilho e outro.
      lowerBound: -.7,
      upperBound: 1,
      duration: _shimmerDuration,
    );
  }

  Widget _content(double titleWidth) {
    Widget line(double width, double height) => Bone(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(height / 2),
    );

    return Row(
      spacing: AppSizes.lg,
      children: [
        const Bone.circle(size: 36),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSizes.sm,
          children: [line(titleWidth, 22), line(90, 12)],
        ),
      ],
    );
  }
}

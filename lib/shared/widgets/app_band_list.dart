import 'package:flutter/material.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';

/// Conteúdo de uma faixa da [AppBandList].
class AppBandData {
  const AppBandData({
    required this.color,
    required this.facetColor,
    required this.child,
    this.photo,
    this.coverColors = const [],
    this.height,
    this.onTap,
    this.id,
    this.wrap,
  });

  final Color color;
  final Color facetColor;
  final Widget child;
  final Photo? photo;

  /// Ver `AppBand.coverColors`.
  final List<Color> coverColors;

  /// Só se for diferente da altura das outras.
  final double? height;
  final VoidCallback? onTap;

  /// Id do registro. Com ele, a faixa desliza quando muda de lugar na lista e vira o
  /// topo da tela que abre (ver `AppBandHero`).
  final String? id;

  /// Envolve a faixa inteira, para gestos além do toque.
  final Widget Function(Widget band)? wrap;
}

/// Faixas encaixadas umas nas outras, para qualquer quantidade.
///
/// A última sempre termina inclinada, com o fundo da tela aparecendo embaixo,
/// para ficar claro que a lista acabou.
///
/// Uma linha sutil separa cada faixa da anterior.
///
/// Não rola sozinha: coloque dentro de uma área rolável.
class AppBandList extends StatelessWidget {
  const AppBandList({
    super.key,
    required this.bands,
    required this.bandHeight,
    this.bottomInset = 0,
    this.firstIndex = 0,
  });

  final List<AppBandData> bands;

  /// Altura de cada faixa, contando o encaixe com a seguinte.
  final double bandHeight;

  /// Espaço livre depois da última faixa, para barra e botões não a cobrirem.
  final double bottomInset;

  /// Muda por qual inclinação a lista começa (ver `AppBand.index`).
  final int firstIndex;

  static const Duration _slide = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final tops = [0.0];
    for (final band in bands) {
      tops.add(tops.last + (band.height ?? bandHeight) - AppBand.slant);
    }

    return SizedBox(
      height: tops.last + AppBand.slant + bottomInset,
      child: Stack(
        children: [
          for (final (index, band) in bands.indexed)
            AnimatedPositioned(
              key: band.id == null ? null : ValueKey(band.id),
              duration:
                  band.id == null || MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : _slide,
              curve: Curves.easeInOutCubic,
              top: tops[index],
              left: 0,
              right: 0,
              height: band.height ?? bandHeight,
              child: _band(band, index),
            ),
        ],
      ),
    );
  }

  Widget _band(AppBandData data, int index) {
    final band = AppBand(
      index: firstIndex + index,
      color: data.color,
      facetColor: data.facetColor,
      photo: data.photo,
      coverColors: data.coverColors,
      hasDivider: index > 0,
      closed: index == bands.length - 1,
      onTap: data.onTap,
      child: data.child,
    );
    final id = data.id;
    final result = id == null ? band : AppBandHero.band(id: id, child: band);
    return data.wrap?.call(result) ?? result;
  }
}

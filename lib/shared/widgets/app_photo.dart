import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/storage/image_storage.dart';

/// Foto que preenche o espaço, a partir do recorte escolhido. Carrega em um
/// tamanho próximo ao da tela, para não pesar em listas.
///
/// Se o arquivo não abrir ou ainda estiver vindo da nuvem, fica transparente e a
/// cor de trás aparece.
class AppPhoto extends StatelessWidget {
  const AppPhoto(this.photo, {super.key});

  final Photo photo;

  /// Folga para fotos deitadas em um espaço em pé, e vice-versa.
  static const double _cropMargin = 1.5;
  static const int _minCacheWidth = 256;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ImageStorage.instance.downloads,
      builder: (context, _, _) =>
          photo.file.existsSync() ? _cropped() : const SizedBox.shrink(),
    );
  }

  Widget _cropped() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final crop = photo.crop;
        if (crop == null) {
          return _image(
            context,
            size,
            fit: BoxFit.cover,
            loadWidth: size.longestSide * _cropMargin,
          );
        }

        // Tamanho da foto inteira para o recorte cobrir todo o espaço.
        final width = math.max(
          size.width / crop.width,
          size.height * crop.imageRatio / crop.height,
        );
        final height = width / crop.imageRatio;
        return ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: size.width / 2 - (crop.left + crop.width / 2) * width,
                top: size.height / 2 - (crop.top + crop.height / 2) * height,
                child: _image(
                  context,
                  Size(width, height),
                  fit: BoxFit.fill,
                  loadWidth: width,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _image(
    BuildContext context,
    Size size, {
    required BoxFit fit,
    required double loadWidth,
  }) {
    // Em degraus, para não recarregar a cada passo do zoom.
    final pixels = loadWidth * MediaQuery.devicePixelRatioOf(context);
    var cacheWidth = _minCacheWidth;
    while (cacheWidth < pixels) {
      cacheWidth *= 2;
    }

    return Image.file(
      photo.file,
      width: size.width,
      height: size.height,
      fit: fit,
      cacheWidth: cacheWidth,
      excludeFromSemantics: true,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }
}

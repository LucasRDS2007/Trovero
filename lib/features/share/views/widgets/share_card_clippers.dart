import 'package:flutter/material.dart';
import 'package:trovero/shared/widgets/app_band.dart';

/// Borda de cima inclinada, como nas faixas das listas. O lado que fica mais alto
/// alterna com [index].
class ShareCardBandClipper extends CustomClipper<Path> {
  const ShareCardBandClipper([this.index = 0]);

  final int index;

  @override
  Path getClip(Size size) => AppBand.outline(size, index);

  @override
  bool shouldReclip(ShareCardBandClipper old) => old.index != index;
}

/// Lado esquerdo inclinado.
class ShareCardSideClipper extends CustomClipper<Path> {
  const ShareCardSideClipper();

  static const double _lean = 44;

  @override
  Path getClip(Size size) => Path()
    ..addPolygon([
      const Offset(_lean, 0),
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(0, size.height),
    ], true);

  @override
  bool shouldReclip(ShareCardSideClipper old) => false;
}

import 'package:flutter/widgets.dart';
import 'package:trovero/shared/models/photo.dart';

/// Posição e zoom de uma foto dentro do recorte do app.
class PhotoCropController extends ChangeNotifier {
  PhotoCropController(this._photo, this._imageRatio) {
    final crop = _photo.crop;
    if (crop == null) return;
    _zoom = (_fullSize.width / crop.width).clamp(1, maxZoom);
    _center = Offset(crop.left + crop.width / 2, crop.top + crop.height / 2);
  }

  /// Mais que isso, a foto perde nitidez.
  static const double maxZoom = 4;

  final Photo _photo;
  final double _imageRatio;

  double get zoom => _zoom;
  double _zoom = 1;

  /// Centro do recorte, em frações da foto.
  Offset _center = const Offset(.5, .5);

  /// Maior recorte que cabe na foto, em frações dela.
  Size get _fullSize => _imageRatio > PhotoCrop.frameRatio
      ? Size(PhotoCrop.frameRatio / _imageRatio, 1)
      : Size(1, _imageRatio / PhotoCrop.frameRatio);

  Size get _size => _fullSize / _zoom;

  /// A foto com o recorte atual.
  Photo get photo => (
    file: _photo.file,
    crop: PhotoCrop(
      left: _center.dx - _size.width / 2,
      top: _center.dy - _size.height / 2,
      width: _size.width,
      height: _size.height,
      imageRatio: _imageRatio,
    ),
  );

  /// Arrasta a foto. [delta] é uma fração do tamanho do recorte.
  void move(Offset delta) {
    _center -= Offset(delta.dx * _size.width, delta.dy * _size.height);
    _keepInside();
  }

  /// Muda o zoom mantendo parado o ponto [focus], medido a partir do centro, em
  /// frações do recorte.
  void zoomTo(double zoom, {Offset focus = Offset.zero}) {
    final before = _size;
    _zoom = zoom.clamp(1, maxZoom);
    _center += Offset(
      focus.dx * (before.width - _size.width),
      focus.dy * (before.height - _size.height),
    );
    _keepInside();
  }

  /// O recorte nunca passa da borda da foto.
  void _keepInside() {
    final half = _size / 2;
    _center = Offset(
      _center.dx.clamp(half.width, 1 - half.width),
      _center.dy.clamp(half.height, 1 - half.height),
    );
    notifyListeners();
  }
}

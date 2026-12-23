import 'dart:io';

/// Uma foto no aparelho e a parte dela que o app mostra. Sem [crop], é o centro.
typedef Photo = ({File file, PhotoCrop? crop});

/// Parte escolhida de uma foto, em frações (de 0 a 1) da largura e da altura.
/// A foto continua inteira, para poder ser ajustada de novo.
class PhotoCrop {
  const PhotoCrop({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.imageRatio,
  });

  factory PhotoCrop.fromMap(Map<dynamic, dynamic> map) => PhotoCrop(
    left: (map['left'] as num).toDouble(),
    top: (map['top'] as num).toDouble(),
    width: (map['width'] as num).toDouble(),
    height: (map['height'] as num).toDouble(),
    imageRatio: (map['imageRatio'] as num).toDouble(),
  );

  /// Largura dividida pela altura do recorte: a da foto nos detalhes.
  static const double frameRatio = 1.3;

  final double left;
  final double top;
  final double width;
  final double height;

  /// Largura dividida pela altura da foto inteira.
  final double imageRatio;

  Map<String, dynamic> toMap() => {
    'left': left,
    'top': top,
    'width': width,
    'height': height,
    'imageRatio': imageRatio,
  };
}

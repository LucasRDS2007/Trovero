import 'package:trovero/shared/models/photo.dart';

/// De onde a imagem veio.
enum ImageSource { gallery, search }

/// Referência a uma imagem: um arquivo na pasta do app ou um endereço na
/// internet. Pelo menos um dos dois é obrigatório.
class ImageRef {
  const ImageRef({
    required this.source,
    this.fileName,
    this.remoteUrl,
    this.crop,
  }) : assert(fileName != null || remoteUrl != null);

  factory ImageRef.fromMap(Map<dynamic, dynamic> map) {
    final crop = map['crop'] as Map?;
    return ImageRef(
      source: ImageSource.values.byName(map['source'] as String),
      fileName: map['fileName'] as String?,
      remoteUrl: map['remoteUrl'] as String?,
      crop: crop == null ? null : PhotoCrop.fromMap(crop),
    );
  }

  final ImageSource source;

  /// Só o nome do arquivo: o caminho completo pode mudar.
  final String? fileName;
  final String? remoteUrl;

  /// Parte da foto que aparece. Sem ela, é o centro.
  final PhotoCrop? crop;

  Map<String, dynamic> toMap() => {
    'source': source.name,
    'fileName': fileName,
    'remoteUrl': remoteUrl,
    'crop': crop?.toMap(),
  };
}

import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

/// Envia uma imagem para outro app, pela lista de apps do celular.
class ImageShareRepository {
  const ImageShareRepository();

  static const String _fileName = 'trovero.png';

  Future<void> send(Uint8List png) => SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(png, mimeType: 'image/png', name: _fileName)],
      fileNameOverrides: const [_fileName],
    ),
  );
}

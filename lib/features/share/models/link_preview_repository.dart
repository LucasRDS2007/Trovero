import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:trovero/shared/firebase/feature_flags.dart';
import 'package:trovero/features/share/models/link_preview.dart';
import 'package:trovero/shared/network/http_client.dart';
import 'package:uuid/uuid.dart';

/// Busca o título e a imagem de um link, direto do celular para o site. Nem todo
/// site deixa: sem resposta útil, retorna `null`, e a pessoa preenche.
class LinkPreviewRepository {
  LinkPreviewRepository([HttpClient? client])
    : _client = client ?? HttpClient();

  final HttpClient _client;
  static const FeatureFlags _flags = FeatureFlags();

  /// O YouTube, por exemplo, só põe o título depois de 800 KB.
  static const int _maxPageBytes = 2 * 1024 * 1024;
  static const int _maxImageBytes = 2 * 1024 * 1024;
  static const Duration _timeout = Duration(seconds: 12);
  static const Map<String, String> _headers = {
    'user-agent': 'Mozilla/5.0 (compatible; LinkPreview/1.0)',
    'accept-language': 'pt-BR,pt;q=0.9,en;q=0.5',
  };

  Future<LinkPreview?> fetch(String link) async {
    if (!_flags.hasLinkPreview) return null;
    try {
      final page = await _client
          .getBytes(
            link,
            maxBytes: _maxPageBytes,
            headers: {..._headers, 'accept': 'text/html'},
          )
          .timeout(_timeout);
      // Fora da tela, porque uma página grande demora para ler. O link pode ser um
      // atalho, como maps.app.goo.gl: vale o endereço final.
      return await compute(_read, (page.bytes, page.url.toString()));
    } catch (_) {
      return null;
    }
  }

  static LinkPreview _read((Uint8List, String) page) =>
      LinkPreview.parse(LinkPreview.textOf(page.$1), link: page.$2);

  /// Guarda a imagem em um arquivo temporário.
  Future<File?> downloadImage(String url) async {
    try {
      final image = await _client
          .getBytes(
            url,
            maxBytes: _maxImageBytes,
            headers: {..._headers, 'accept': 'image/jpeg,image/png,image/webp'},
          )
          .timeout(_timeout);
      if (!image.isComplete || !_isPhoto(image.bytes)) return null;
      final file = File(
        '${Directory.systemTemp.path}/${const Uuid().v4()}.jpg',
      );
      return await file.writeAsBytes(image.bytes);
    } catch (_) {
      return null;
    }
  }

  /// JPEG, PNG ou WebP, pelos primeiros bytes. Desenhos em SVG não servem.
  static bool _isPhoto(Uint8List bytes) {
    if (bytes.length < 12) return false;
    bool has(int start, List<int> signature) =>
        signature.indexed.every((entry) => bytes[start + entry.$1] == entry.$2);
    return has(0, const [0xFF, 0xD8, 0xFF]) ||
        has(0, const [0x89, 0x50, 0x4E, 0x47]) ||
        (has(0, 'RIFF'.codeUnits) && has(8, 'WEBP'.codeUnits));
  }
}

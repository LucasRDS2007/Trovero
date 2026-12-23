import 'dart:io';

import 'package:trovero/features/share/models/link_preview.dart';
import 'package:trovero/features/share/models/link_preview_repository.dart';

/// Páginas de mentira, sem internet. Sem [preview], o site não respondeu.
class FakeLinkPreviewRepository implements LinkPreviewRepository {
  FakeLinkPreviewRepository({this.preview, this.image, this.beforeAnswer});

  final LinkPreview? preview;
  final File? image;

  /// Segura a resposta, para simular um site lento.
  final Future<void> Function()? beforeAnswer;

  @override
  Future<LinkPreview?> fetch(String link) async {
    await beforeAnswer?.call();
    return preview;
  }

  @override
  Future<File?> downloadImage(String url) async => image;
}

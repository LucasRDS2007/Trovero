import 'dart:io';

import 'package:flutter/services.dart';
import 'package:trovero/features/share/models/shared_content.dart';

/// Recebe o que outros apps compartilham com o Trovero. A parte do Android está
/// na `MainActivity`.
class ShareRepository {
  const ShareRepository();

  static const MethodChannel _channel = MethodChannel('com.trovero.app/share');

  /// O que está esperando, ou `null`. Cada conteúdo é entregue uma vez só.
  /// Falha com [PlatformException] se for uma imagem que não abre.
  Future<SharedContent?> take() async {
    try {
      final shared = await _channel.invokeMapMethod<String, String?>('take');
      final text = (shared?['text'] ?? '').trim();
      final image = shared?['image'];
      return text.isEmpty && image == null
          ? null
          : SharedContent.parse(
              text: text,
              title: shared!['title'],
              image: image == null ? null : File(image),
            );
    } on MissingPluginException {
      return null; // Só existe no Android.
    }
  }

  /// Avisa quando algo chega com o app já aberto. Passe `null` para parar.
  void listen(VoidCallback? onShared) => _channel.setMethodCallHandler(
    onShared == null ? null : (_) async => onShared(),
  );
}

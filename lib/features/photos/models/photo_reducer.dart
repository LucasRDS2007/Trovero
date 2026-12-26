import 'dart:io';

import 'package:flutter/services.dart';

/// Reduz e comprime uma foto escolhida, para economizar a nuvem. A cópia não leva o que
/// a câmera grava junto, como a data, o aparelho e o local. O trabalho é feito no
/// Android, pelo `ReducedPhoto`.
abstract final class PhotoReducer {
  static const MethodChannel _channel = MethodChannel('com.trovero.app/photos');

  /// Falha com [PlatformException] se o arquivo não for uma imagem que o app abre.
  static Future<File> reduce(File original) async {
    final path = await _channel.invokeMethod<String>('reduce', original.path);
    final reduced = File(path!);
    if (reduced.path != original.path) {
      original.delete().ignore();
    }
    return reduced;
  }
}

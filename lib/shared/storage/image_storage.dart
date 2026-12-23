import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:uuid/uuid.dart';

/// Fotos guardadas na pasta do app. Os dados levam só o [ImageRef].
class ImageStorage {
  ImageStorage._();

  static final ImageStorage instance = ImageStorage._();

  late Directory _folder;

  /// Muda a cada foto que chega da nuvem, para as telas mostrarem.
  ValueListenable<int> get downloads => _downloads;
  final ValueNotifier<int> _downloads = ValueNotifier(0);

  /// Prepara a pasta. Os testes passam a deles em [folder].
  Future<void> load({Directory? folder}) async {
    _folder =
        folder ??
        Directory('${(await getApplicationDocumentsDirectory()).path}/images');
    await _folder.create(recursive: true);
  }

  /// Copia a foto para o app, que não depende mais do arquivo original.
  ImageRef saveFromGallery(Photo photo) {
    final fileName = '${const Uuid().v4()}.jpg';
    photo.file.copySync('${_folder.path}/$fileName');
    return ImageRef(
      source: ImageSource.gallery,
      fileName: fileName,
      crop: photo.crop,
    );
  }

  /// A foto de [image], ou `null` se ela não está no aparelho.
  Photo? photoOf(ImageRef? image) {
    final fileName = image?.fileName;
    if (fileName == null) return null;
    return (file: fileOf(fileName), crop: image!.crop);
  }

  File fileOf(String fileName) => File('${_folder.path}/$fileName');

  /// Guarda uma foto baixada da nuvem.
  void saveBytes(String fileName, Uint8List bytes) {
    // Com outro nome até terminar, para nunca sobrar uma foto pela metade.
    final file = fileOf('$fileName.part')..writeAsBytesSync(bytes);
    file.renameSync(fileOf(fileName).path);
    _downloads.value++;
  }

  void deleteAll() {
    for (final file in _folder.listSync()) {
      file.deleteSync();
    }
  }

  void delete(ImageRef? image) {
    final file = photoOf(image)?.file;
    if (file != null && file.existsSync()) file.deleteSync();
  }
}

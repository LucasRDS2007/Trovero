import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:uuid/uuid.dart';

/// Fotos guardadas na pasta do app. Os dados levam só o [ImageRef].
class ImageStorage {
  ImageStorage._();

  static final ImageStorage instance = ImageStorage._();

  late Directory _folder;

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
    return (file: File('${_folder.path}/$fileName'), crop: image!.crop);
  }

  void delete(ImageRef? image) {
    final file = photoOf(image)?.file;
    if (file != null && file.existsSync()) file.deleteSync();
  }
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trovero/features/photos/controllers/photo_crop_controller.dart';
import 'package:trovero/shared/models/image_ref.dart';
import 'package:trovero/shared/models/photo.dart';

void main() {
  final Photo photo = (file: File('a.jpg'), crop: null);

  for (final ratio in [.5, 1.0, PhotoCrop.frameRatio, 3.0]) {
    test('Recorte fica na foto e na proporção certa: $ratio', () {
      final controller = PhotoCropController(photo, ratio);
      void check() {
        final crop = controller.photo.crop!;
        expect(crop.left, greaterThanOrEqualTo(-1e-9));
        expect(crop.top, greaterThanOrEqualTo(-1e-9));
        expect(crop.left + crop.width, lessThanOrEqualTo(1 + 1e-9));
        expect(crop.top + crop.height, lessThanOrEqualTo(1 + 1e-9));
        expect(
          crop.width * ratio / crop.height,
          closeTo(PhotoCrop.frameRatio, 1e-9),
        );
      }

      check();
      controller.zoomTo(3, focus: const Offset(.5, -.5));
      check();
      controller.move(const Offset(-50, 50));
      check();
      // Afastar perto da borda não deixa espaço vazio.
      controller.zoomTo(0);
      expect(controller.zoom, 1);
      check();
    });
  }

  test('Aproximar mantém parado o ponto entre os dedos', () {
    final controller = PhotoCropController(photo, PhotoCrop.frameRatio);
    controller.zoomTo(2, focus: const Offset(.25, 0));
    final crop = controller.photo.crop!;
    // O ponto a 75% da foto continua a 75% do recorte.
    expect(crop.left + crop.width * .75, closeTo(.75, 1e-9));
  });

  test('Reabre no mesmo ajuste, depois de salvo', () {
    final first = PhotoCropController(photo, .7)
      ..zoomTo(2.5)
      ..move(const Offset(.2, -.3));
    final image = ImageRef.fromMap(
      ImageRef(
        source: ImageSource.gallery,
        fileName: 'a.jpg',
        crop: first.photo.crop,
      ).toMap(),
    );
    final again = PhotoCropController((file: photo.file, crop: image.crop), .7);
    expect(again.zoom, closeTo(2.5, 1e-9));
    expect(again.photo.crop!.left, closeTo(first.photo.crop!.left, 1e-9));
    expect(again.photo.crop!.top, closeTo(first.photo.crop!.top, 1e-9));
  });

  test('Foto salva antes do ajuste existir continua abrindo', () {
    final image = ImageRef.fromMap({'source': 'gallery', 'fileName': 'a.jpg'});
    expect(image.crop, isNull);
  });
}

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trovero/shared/storage/image_storage.dart';
import 'package:trovero/shared/theme/app_theme.dart';
import 'package:trovero/shared/widgets/app_band.dart';

void main() {
  const band = Color(0xFF0000FF);
  const photoColor = Color(0xFFFF0000);

  testWidgets('A foto que chega da nuvem respeita o corte inclinado', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('trovero_photo');
    addTearDown(() => folder.deleteSync(recursive: true));
    final bytes = (await tester.runAsync(() async {
      await ImageStorage.instance.load(folder: folder);
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(photoColor, BlendMode.src);
      final image = await recorder.endRecording().toImage(40, 40);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    }))!;

    final key = GlobalKey();
    final file = ImageStorage.instance.fileOf('foto.jpg');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: 400,
              child: AppBand(
                color: band,
                photo: (file: file, crop: null),
                minHeight: 156,
                child: const SizedBox(),
              ),
            ),
          ),
        ),
      ),
    );
    ImageStorage.instance.saveBytes('foto.jpg', bytes);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await tester.pump();

    final pixels = (await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await boundary.toImage()).toByteData();
    }))!;
    Color at(int x, int y) {
      final offset = (y * 400 + x) * 4;
      return Color.fromARGB(
        pixels.getUint8(offset + 3),
        pixels.getUint8(offset),
        pixels.getUint8(offset + 1),
        pixels.getUint8(offset + 2),
      );
    }

    expect(at(350, 80), photoColor);
    // À esquerda do corte da foto e acima da borda inclinada da faixa.
    expect(at(245, 40), band);
    expect(at(280, 2).a, 0);
  });
}

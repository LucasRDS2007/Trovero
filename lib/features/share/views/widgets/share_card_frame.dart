import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_theme.dart';

/// Mostra um cartão no espaço que houver e o transforma em imagem.
///
/// O cartão sai igual em qualquer celular: sempre no tema escuro, no mesmo tamanho e
/// sem seguir o tamanho de fonte do aparelho.
class ShareCardFrame extends StatefulWidget {
  const ShareCardFrame({super.key, required this.format, required this.child});

  final ShareCardFormat format;
  final Widget child;

  @override
  State<ShareCardFrame> createState() => ShareCardFrameState();
}

class ShareCardFrameState extends State<ShareCardFrame> {
  final _card = GlobalKey();

  Future<Uint8List> toPng() async {
    final boundary =
        _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: ShareCardFormat.imageScale,
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: context.l10n.shareCardPreview,
      child: ExcludeSemantics(
        // O contorno fica só na prévia, fora da imagem.
        child: FittedBox(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.of(context).border),
            ),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.noScaling,
                devicePixelRatio: ShareCardFormat.imageScale,
              ),
              child: Theme(
                data: AppTheme.dark,
                child: RepaintBoundary(
                  key: _card,
                  child: SizedBox.fromSize(
                    size: widget.format.size,
                    child: Material(child: widget.child),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

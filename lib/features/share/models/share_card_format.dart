import 'dart:ui';

import 'package:trovero/l10n/l10n.dart';

/// O que um cartão mostra.
enum ShareCardKind { year, item, collection }

/// Formatos de um cartão para compartilhar.
enum ShareCardFormat {
  /// Em pé, para stories e status.
  story(Size(360, 640)),

  /// Quadrado, para conversas.
  square(Size(360, 360));

  const ShareCardFormat(this.size);

  /// Tamanho em que o cartão é desenhado, igual em qualquer celular.
  final Size size;

  /// Quanto a imagem é maior que o desenho: 1080 px de largura.
  static const double imageScale = 3;

  String labelIn(AppLocalizations l10n) => switch (this) {
    story => l10n.shareFormatStory,
    square => l10n.shareFormatSquare,
  };
}

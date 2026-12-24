import 'package:flutter/material.dart';

/// Título que diminui até caber: nunca corta uma palavra no meio e só usa
/// reticências depois de chegar em [minFontSize].
class AppFittedTitle extends StatelessWidget {
  const AppFittedTitle(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 2,
    this.minFontSize = 24,
    this.isHeader = true,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final double minFontSize;

  /// Anuncia como título de tela para leitores de tela.
  final bool isHeader;
  final TextAlign? textAlign;

  static const double _step = 2;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);

    return MetaData(
      // Para o `AppBandHero` achar o título.
      metaData: this,
      child: Semantics(
        header: isHeader,
        child: LayoutBuilder(
          builder: (context, constraints) {
            var fitted = style;
            var fits = _measure(fitted, scaler, constraints.maxWidth);
            while (fitted.fontSize! > minFontSize &&
                !(fits.words && fits.lines)) {
              fitted = _resize(fitted.fontSize! - _step);
              fits = _measure(fitted, scaler, constraints.maxWidth);
            }
            return Text(
              text,
              style: fitted,
              textAlign: textAlign,
              // Em uma linha só, a palavra que não cabe ganha reticências.
              maxLines: fits.words ? maxLines : 1,
              overflow: TextOverflow.ellipsis,
            );
          },
        ),
      ),
    );
  }

  ({bool words, bool lines}) _measure(
    TextStyle style,
    TextScaler scaler,
    double maxWidth,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: maxLines,
    )..layout();
    // Sem limite de largura, `minIntrinsicWidth` é a largura da maior palavra.
    final wordsFit = painter.minIntrinsicWidth <= maxWidth;
    painter.layout(maxWidth: maxWidth);
    final linesFit = !painter.didExceedMaxLines;
    painter.dispose();
    return (words: wordsFit, lines: linesFit);
  }

  /// Mantém o espaçamento entre letras proporcional ao tamanho.
  TextStyle _resize(double fontSize) => style.copyWith(
    fontSize: fontSize,
    letterSpacing: (style.letterSpacing ?? 0) * fontSize / style.fontSize!,
  );
}

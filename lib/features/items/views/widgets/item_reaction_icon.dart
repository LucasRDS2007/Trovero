import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item_reaction.dart';

/// Pedra de uma reação: minério, minério com cristal, cristal, gema e diamante.
///
/// Usa tons de uma cor só. Com [isVivid], para tamanhos grandes, a cor vai de
/// apagada a viva conforme a pedra é lapidada.
class ItemReactionIcon extends StatelessWidget {
  const ItemReactionIcon({
    super.key,
    required this.reaction,
    required this.color,
    this.size = 22,
    this.isVivid = false,
  });

  final ItemReaction reaction;
  final Color color;
  final double size;
  final bool isVivid;

  /// Estrela de quatro pontas, o brilho das joias.
  static Path sparkle(Offset center, double radius) {
    final waist = radius * .28;
    return Path()..addPolygon([
      center.translate(0, -radius),
      center.translate(waist, -waist),
      center.translate(radius, 0),
      center.translate(waist, waist),
      center.translate(0, radius),
      center.translate(-waist, waist),
      center.translate(-radius, 0),
      center.translate(-waist, -waist),
    ], true);
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ReactionPainter(
        reaction,
        color,
        isVivid,
        isOnDark: Theme.of(context).brightness == Brightness.dark,
      ),
    );
  }
}

/// Uma face: a luz que recebe, de 0 a 1, e os cantos.
typedef _Face = (double light, List<Offset> corners);

class _ReactionPainter extends CustomPainter {
  const _ReactionPainter(
    this.reaction,
    this.color,
    this.isVivid, {
    required this.isOnDark,
  });

  /// Lado do quadro em que os pontos abaixo foram desenhados.
  static const double _artboard = 100;

  // Bloco baixo e largo, com uma rachadura aberta no alto.
  static const List<_Face> _rock = [
    (.85, [Offset(5, 64), Offset(19, 38), Offset(40, 32), Offset(52, 62)]),
    (.6, [Offset(52, 62), Offset(63, 36), Offset(80, 33), Offset(95, 62)]),
    (.4, [Offset(5, 64), Offset(52, 62), Offset(54, 88), Offset(18, 86)]),
    (.15, [Offset(52, 62), Offset(95, 62), Offset(85, 86), Offset(54, 88)]),
  ];

  // Um cristal alto saindo de um bloco menor.
  static const List<_Face> _sprout = [
    (
      .5,
      [
        Offset(5, 73),
        Offset(20, 53),
        Offset(80, 49),
        Offset(95, 68),
        Offset(48, 77),
      ],
    ),
    (.3, [Offset(5, 73), Offset(48, 77), Offset(44, 96), Offset(17, 92)]),
    (.1, [Offset(48, 77), Offset(95, 68), Offset(86, 90), Offset(44, 96)]),
    (.75, [Offset(33, 63), Offset(43, 22), Offset(60, 3), Offset(49, 68)]),
    (1, [Offset(60, 3), Offset(71, 25), Offset(63, 65), Offset(49, 68)]),
  ];

  // Cristal em pé, já solto da rocha.
  static const List<_Face> _crystal = [
    (.95, [Offset(50, 4), Offset(73, 28), Offset(46, 36), Offset(27, 28)]),
    (.35, [Offset(27, 28), Offset(46, 36), Offset(50, 96), Offset(27, 72)]),
    (.65, [Offset(46, 36), Offset(73, 28), Offset(73, 72), Offset(50, 96)]),
  ];

  // Gema octogonal, com a mesa no centro.
  static const List<_Face> _gem = [
    (
      .8,
      [
        Offset(10, 32),
        Offset(32, 10),
        Offset(68, 10),
        Offset(90, 32),
        Offset(70, 40),
        Offset(60, 30),
        Offset(40, 30),
        Offset(30, 40),
      ],
    ),
    (.4, [Offset(90, 32), Offset(90, 68), Offset(70, 60), Offset(70, 40)]),
    (
      .15,
      [
        Offset(90, 68),
        Offset(68, 90),
        Offset(32, 90),
        Offset(10, 68),
        Offset(30, 60),
        Offset(40, 70),
        Offset(60, 70),
        Offset(70, 60),
      ],
    ),
    (.55, [Offset(10, 68), Offset(10, 32), Offset(30, 40), Offset(30, 60)]),
    (
      1,
      [
        Offset(40, 30),
        Offset(60, 30),
        Offset(70, 40),
        Offset(70, 60),
        Offset(60, 70),
        Offset(40, 70),
        Offset(30, 60),
        Offset(30, 40),
      ],
    ),
  ];

  // Diamante, menor que o quadro para os brilhos caberem em volta.
  static const List<_Face> _diamond = [
    (.7, [Offset(28, 30), Offset(8, 52), Offset(36, 52)]),
    (1, [Offset(28, 30), Offset(72, 30), Offset(64, 52), Offset(36, 52)]),
    (.5, [Offset(72, 30), Offset(92, 52), Offset(64, 52)]),
    (.75, [Offset(8, 52), Offset(50, 52), Offset(50, 96)]),
    (.2, [Offset(50, 52), Offset(92, 52), Offset(50, 96)]),
  ];

  /// Centro e tamanho de cada brilho.
  static const List<(Offset, double)> _sparkles = [
    (Offset(84, 15), 14),
    (Offset(14, 19), 9),
  ];

  final ItemReaction reaction;
  final Color color;
  final bool isVivid;
  final bool isOnDark;

  List<_Face> get _faces => switch (reaction) {
    ItemReaction.hated => _rock,
    ItemReaction.disliked => _sprout,
    ItemReaction.ok => _crystal,
    ItemReaction.liked => _gem,
    ItemReaction.loved => _diamond,
  };

  /// Quanto da cor cada pedra já mostra.
  double get _polish => switch (reaction) {
    ItemReaction.hated => .12,
    ItemReaction.disliked => .35,
    ItemReaction.ok => .6,
    ItemReaction.liked || ItemReaction.loved => 1,
  };

  Color _colorOf(double light) {
    if (!isVivid) {
      // Com cor escura, em fundo claro, a face iluminada é a que leva menos cor.
      final isDark =
          ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
      return color.withValues(alpha: .4 + .6 * (isDark ? 1 - light : light));
    }

    final hsl = HSLColor.fromColor(color);
    // A rocha é escura e sem contraste; a joia vai do profundo ao quase branco.
    final darkest = .26 + .06 * _polish;
    // Em fundo claro, a face mais clara não pode sumir nele.
    final lightest = .46 + (isOnDark ? .46 : .32) * _polish;
    return hsl
        .withSaturation(hsl.saturation * _polish)
        .withLightness(darkest + (lightest - darkest) * light)
        .toColor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _artboard);
    for (final (light, corners) in _faces) {
      final face = Path()..addPolygon(corners, true);
      final faceColor = _colorOf(light);
      canvas.drawPath(face, Paint()..color = faceColor);
      if (!isVivid) continue;
      // Cobre o fio de fundo que sobraria entre duas faces.
      canvas.drawPath(
        face,
        Paint()
          ..color = faceColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8
          ..strokeJoin = StrokeJoin.round,
      );
    }
    if (reaction != ItemReaction.loved) return;
    for (final (center, radius) in _sparkles) {
      canvas.drawPath(
        ItemReactionIcon.sparkle(center, radius),
        Paint()..color = isVivid ? _colorOf(.55) : color,
      );
    }
  }

  @override
  bool shouldRepaint(_ReactionPainter old) =>
      old.reaction != reaction ||
      old.color != color ||
      old.isOnDark != isOnDark ||
      old.isVivid != isVivid;
}

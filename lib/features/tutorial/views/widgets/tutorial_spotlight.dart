import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/items/views/widgets/item_status_button.dart';
import 'package:trovero/features/items/views/widgets/item_tile.dart';
import 'package:trovero/features/tutorial/controllers/tutorial_controller.dart';
import 'package:trovero/features/tutorial/models/tutorial_step.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_facet_plate.dart';
import 'package:trovero/shared/widgets/app_invite_band.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Escurece o app e deixa aceso, e tocável, só o que o passo pede, com um "Toque aqui"
/// ao lado. Tocar fora faz o alvo pulsar de novo.
///
/// Nos formulários, nada escurece nem trava: só um contorno mostra o campo que falta
/// e, depois, o botão. Nos painéis, tudo fica livre.
///
/// O alvo é procurado na tela pelo tipo do widget, para as telas do app não
/// precisarem saber do tutorial.
class TutorialSpotlight extends StatefulWidget {
  const TutorialSpotlight({super.key, required this.child});

  final Widget child;

  @override
  State<TutorialSpotlight> createState() => _TutorialSpotlightState();
}

class _TutorialSpotlightState extends State<TutorialSpotlight>
    with SingleTickerProviderStateMixin {
  final GlobalKey _area = GlobalKey();

  /// Três ondas saindo do alvo, e para: movimento sem fim cansa.
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2700),
  );

  /// Onde o alvo estava no último quadro.
  Rect? _last;

  /// O alvo, depois de parar no lugar.
  Rect? _target;

  /// Último alvo que já apareceu inteiro ou foi trazido para a tela. Depois disso, quem
  /// rola é a pessoa.
  Element? _revealed;

  /// Tamanho do último alvo que pulsou: rolar a tela não conta como outro.
  Size? _pulsed;

  @override
  void initState() {
    super.initState();
    _watch();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  /// Confere depois de cada quadro, sem pedir quadros a mais.
  void _watch() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    _locate();
    _watch();
  });

  void _locate() {
    final found = _find();
    final target = found == _last ? found : null;
    if (found != _last || target != _target) {
      setState(() {
        _last = found;
        _target = target;
      });
    }
    if (target != null && target.size != _pulsed) {
      _pulsed = target.size;
      _startPulse();
    }
  }

  void _startPulse() {
    if (!MediaQuery.disableAnimationsOf(context)) _pulse.forward(from: 0);
  }

  Rect? _find() {
    final controller = context.read<TutorialController>();
    final route = controller.openRoute;
    if (route is! PageRoute) return null;
    // Durante a troca de telas, nada está no lugar.
    if (!route.animation!.isCompleted ||
        !route.secondaryAnimation!.isDismissed) {
      return null;
    }

    final area = _area.currentContext!.findRenderObject()! as RenderBox;
    // Em uma lista de itens, a pessoa rola à vontade.
    final isPicking =
        controller.step == TutorialStep.pickItem ||
        controller.step == TutorialStep.pickAnother;
    for (final element in _targetsIn(route, controller)) {
      final box = element.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      final rect = box.localToGlobal(Offset.zero, ancestor: area) & box.size;
      // Outra área do app pode estar montada ao lado, fora da tela.
      if (rect.center.dx < 0 || rect.center.dx > area.size.width) continue;
      final isInside =
          rect.center.dy >= 0 && rect.center.dy <= area.size.height;
      if (isPicking) {
        if (isInside) return rect;
        continue;
      }
      if (element != _revealed) {
        _revealed = element;
        // Com letra grande, o alvo pode ficar cortado ou embaixo de um botão.
        if (!isInside || !_isReachable(box)) {
          _reveal(element, box);
          return null;
        }
      }
      return isInside ? rect : null;
    }
    return null;
  }

  /// Se nada cobre o meio nem o pé do alvo.
  bool _isReachable(RenderBox box) => [.5, .85].every((height) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      box.localToGlobal(Offset(box.size.width / 2, box.size.height * height)),
      View.of(context).viewId,
    );
    return result.path.any((entry) => entry.target == box);
  });

  void _reveal(Element element, RenderBox box) =>
      Scrollable.maybeOf(element, axis: Axis.vertical)?.position.ensureVisible(
        box,
        alignment: .5,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
      );

  List<Element> _targetsIn(
    PageRoute<dynamic> route,
    TutorialController controller,
  ) {
    List<Element> all(bool Function(Widget widget) test) {
      final found = <Element>[];
      void visit(Element element) => test(element.widget)
          ? found.add(element)
          : element.visitChildren(visit);
      route.subtreeContext?.visitChildElements(visit);
      return found;
    }

    return switch (controller.step) {
      TutorialStep.createCategory ||
      TutorialStep.createCollection => all((widget) => widget is AppInviteBand),
      TutorialStep.openCategory || TutorialStep.openCollection => all(
        (widget) =>
            widget is AppBandHero &&
            widget.id == controller.bandId &&
            widget.child is AppBand,
      ),
      TutorialStep.addItem ||
      TutorialStep.addToCollection ||
      TutorialStep.addAnother => all((widget) => widget is AppFacetPlate),
      TutorialStep.chooseStatus => all((widget) => widget is ItemStatusButton),
      TutorialStep.openCollections => all(
        (widget) => widget.key == const ValueKey(HomeTab.collections),
      ),
      TutorialStep.fillCategory ||
      TutorialStep.fillItem ||
      TutorialStep.fillCollection =>
        _isNameEmpty(all((widget) => widget is EditableText))
            ? all((widget) => widget is AppTextField)
            : all((widget) => widget is AppButton),
      TutorialStep.pickItem || TutorialStep.pickAnother =>
        _tileToPick(all((widget) => widget is ItemTile), controller) ??
            all((widget) => widget is AppButton),
      TutorialStep.done => const [],
    };
  }

  /// O nome é sempre o primeiro campo.
  bool _isNameEmpty(List<Element> fields) =>
      fields.isNotEmpty &&
      (fields.first.widget as EditableText).controller.text.trim().isEmpty;

  /// O próximo item a marcar, de preferência de outra categoria. `null` quando já há
  /// o bastante.
  List<Element>? _tileToPick(
    List<Element> tiles,
    TutorialController controller,
  ) {
    final picked = {...controller.collectedCategoryIds};
    var missing = controller.missingItems;
    final free = <Element>[];
    for (final element in tiles) {
      final tile = element.widget as ItemTile;
      if (tile.isSelected ?? false) {
        picked.add(tile.item.categoryId);
        missing--;
      } else {
        free.add(element);
      }
    }
    if (missing <= 0 || free.isEmpty) return null;
    return [
      ...free.where(
        (element) =>
            !picked.contains((element.widget as ItemTile).item.categoryId),
      ),
      ...free,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final step = context.watch<TutorialController>().step;
    final target = _target;

    return Stack(
      key: _area,
      fit: StackFit.expand,
      children: [
        // No fim, o que resta é o botão do guia.
        AbsorbPointer(
          absorbing: step == TutorialStep.done,
          child: widget.child,
        ),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          child: target == null
              ? const SizedBox.shrink()
              : _Highlight(
                  key: ValueKey(target),
                  target: target,
                  pulse: _pulse,
                  locksRest: _locksRest(step),
                  onMissed: _startPulse,
                ),
        ),
      ],
    );
  }

  bool _locksRest(TutorialStep step) => switch (step) {
    TutorialStep.fillCategory ||
    TutorialStep.fillItem ||
    TutorialStep.fillCollection ||
    TutorialStep.pickItem ||
    TutorialStep.pickAnother => false,
    _ => true,
  };
}

/// O contorno do alvo e, se [locksRest], o escuro em volta e o "Toque aqui".
class _Highlight extends StatelessWidget {
  const _Highlight({
    super.key,
    required this.target,
    required this.pulse,
    required this.locksRest,
    required this.onMissed,
  });

  final Rect target;
  final Animation<double> pulse;
  final bool locksRest;

  /// Tocou fora do alvo.
  final VoidCallback onMissed;

  static const double _arrowSize = 34;
  static const double _gap = 12;

  /// Mais escuro que o de um diálogo: só o alvo deve chamar atenção.
  static const double _scrimOpacity = .84;

  @override
  Widget build(BuildContext context) {
    final accent = CategoryColor.bandOf(context, CategoryColor.yellow);
    final paint = CustomPaint(
      size: Size.infinite,
      painter: _SpotlightPainter(
        target,
        pulse: pulse,
        scrim: locksRest
            ? AppColors.of(context).scrim.withValues(alpha: _scrimOpacity)
            : null,
        accent: accent.base,
        ink: accent.ink,
      ),
    );
    if (!locksRest) return IgnorePointer(child: paint);

    return LayoutBuilder(
      builder: (context, area) => Stack(
        fit: StackFit.expand,
        children: [
          Listener(onPointerDown: (_) => onMissed(), child: paint),
          ..._pointer(context, area.biggest, accent),
        ],
      ),
    );
  }

  /// A seta e o "Toque aqui", do lado do alvo que tem mais espaço.
  List<Widget> _pointer(BuildContext context, Size area, BandColors accent) {
    final isBelow = area.height - target.bottom > target.top;
    final near = _gap + (isBelow ? target.bottom : area.height - target.top);
    Widget at(double distance, {double? left, required Widget child}) =>
        Positioned(
          top: isBelow ? distance : null,
          bottom: isBelow ? null : distance,
          left: left ?? AppSizes.lg,
          right: left == null ? AppSizes.lg : null,
          child: IgnorePointer(child: ExcludeSemantics(child: child)),
        );

    return [
      at(
        near,
        left: target.center.dx - _arrowSize / 2,
        child: Icon(
          isBelow ? LucideIcons.arrowUp : LucideIcons.arrowDown,
          size: _arrowSize,
          color: accent.base,
        ),
      ),
      at(
        near + _arrowSize + 2,
        child: Align(
          // Acompanha o alvo, sem sair da tela.
          alignment: Alignment(target.center.dx / area.width * 2 - 1, 0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: accent.base,
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.lg,
                vertical: AppSizes.sm,
              ),
              child: Text(
                context.l10n.tutorialTapHere,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: accent.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter(
    Rect target, {
    required this.pulse,
    required this.scrim,
    required this.accent,
    required this.ink,
  }) : _hole = RRect.fromRectAndRadius(
         target.inflate(6),
         const Radius.circular(16),
       ),
       super(repaint: pulse);

  final RRect _hole;
  final Animation<double> pulse;

  /// `null` deixa o resto da tela como está.
  final Color? scrim;
  final Color accent;

  /// Contorno fino por fora, para o amarelo aparecer também em fundo claro.
  final Color ink;

  static const int _waves = 3;
  static const double _reach = 22;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    if (scrim case final scrim?) {
      canvas.drawDRRect(
        RRect.fromRectAndRadius((Offset.zero & size).inflate(40), Radius.zero),
        _hole,
        Paint()..color = scrim,
      );
    }
    if (pulse.isAnimating) {
      final wave = pulse.value * _waves % 1;
      canvas.drawRRect(
        _hole.inflate(_reach * Curves.easeOut.transform(wave)),
        _stroke(accent.withValues(alpha: 1 - wave), 5),
      );
    }
    canvas
      ..drawRRect(_hole, _stroke(ink, 6))
      ..drawRRect(_hole, _stroke(accent, 4));
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  /// O toque só passa pela parte acesa.
  @override
  bool hitTest(Offset position) => !_hole.contains(position);

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old._hole != _hole || old.scrim != scrim || old.accent != accent;
}

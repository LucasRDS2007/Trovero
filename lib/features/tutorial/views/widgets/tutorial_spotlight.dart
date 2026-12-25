import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/items/views/widgets/item_status_button.dart';
import 'package:trovero/features/tutorial/controllers/tutorial_controller.dart';
import 'package:trovero/features/tutorial/models/tutorial_step.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';
import 'package:trovero/shared/widgets/app_facet_plate.dart';
import 'package:trovero/shared/widgets/app_invite_band.dart';

/// Escurece o app e deixa aceso, e tocável, só o que o passo pede. Nos formulários e
/// painéis, tudo fica livre.
///
/// O alvo é procurado na tela pelo tipo do widget, para as telas do app não
/// precisarem saber do tutorial.
class TutorialSpotlight extends StatefulWidget {
  const TutorialSpotlight({super.key, required this.child});

  final Widget child;

  @override
  State<TutorialSpotlight> createState() => _TutorialSpotlightState();
}

class _TutorialSpotlightState extends State<TutorialSpotlight> {
  final GlobalKey _area = GlobalKey();

  /// Onde o alvo estava no último quadro.
  Rect? _last;

  /// O alvo, depois de parar no lugar.
  Rect? _target;

  @override
  void initState() {
    super.initState();
    _watch();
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
  }

  Rect? _find() {
    final controller = context.read<TutorialController>();
    final test = _testFor(controller);
    final route = controller.openRoute;
    if (test == null || route is! PageRoute) return null;
    // Durante a troca de telas, nada está no lugar.
    if (!route.animation!.isCompleted ||
        !route.secondaryAnimation!.isDismissed) {
      return null;
    }

    final area = _area.currentContext!.findRenderObject()! as RenderBox;
    Rect? found;
    void visit(Element element) {
      if (found != null) return;
      if (!test(element.widget)) return element.visitChildren(visit);
      final box = element.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      final rect = box.localToGlobal(Offset.zero, ancestor: area) & box.size;
      // Outra área do app pode estar montada fora da tela.
      if ((Offset.zero & area.size).contains(rect.center)) found = rect;
    }

    route.subtreeContext?.visitChildElements(visit);
    return found;
  }

  bool Function(Widget widget)? _testFor(TutorialController controller) =>
      switch (controller.step) {
        TutorialStep.createCategory ||
        TutorialStep.createCollection => (widget) => widget is AppInviteBand,
        TutorialStep.openCategory || TutorialStep.openCollection =>
          (widget) =>
              widget is AppBandHero &&
              widget.id == controller.bandId &&
              widget.child is AppBand,
        TutorialStep.addItem ||
        TutorialStep.addToCollection => (widget) => widget is AppFacetPlate,
        TutorialStep.chooseStatus => (widget) => widget is ItemStatusButton,
        TutorialStep.openCollections =>
          (widget) => widget.key == const ValueKey(HomeTab.collections),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final step = context.watch<TutorialController>().step;
    final colors = AppColors.of(context);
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
              : CustomPaint(
                  key: ValueKey(target),
                  size: Size.infinite,
                  painter: _SpotlightPainter(
                    target,
                    scrim: colors.scrim,
                    border: colors.focus,
                  ),
                ),
        ),
      ],
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter(Rect target, {required this.scrim, required this.border})
    : _hole = RRect.fromRectAndRadius(
        target.inflate(6),
        const Radius.circular(16),
      );

  final RRect _hole;
  final Color scrim;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawDRRect(
        RRect.fromRectAndRadius((Offset.zero & size).inflate(40), Radius.zero),
        _hole,
        Paint()..color = scrim,
      )
      ..drawRRect(
        _hole,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
  }

  /// O toque só passa pela parte acesa.
  @override
  bool hitTest(Offset position) => !_hole.contains(position);

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old._hole != _hole || old.scrim != scrim || old.border != border;
}

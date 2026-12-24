import 'package:flutter/material.dart';

/// Como uma tela entra: aparece rápido, subindo de leve. A de trás fica parada, para
/// a faixa tocada crescer sobre ela (ver `AppBandHero`).
class AppPageTransitions extends PageTransitionsBuilder {
  const AppPageTransitions();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _FadeUp(animation: animation, child: child);
}

class _FadeUp extends StatefulWidget {
  const _FadeUp({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_FadeUp> createState() => _FadeUpState();
}

class _FadeUpState extends State<_FadeUp> {
  static final Animatable<Offset> _offset = Tween(
    begin: const Offset(0, .04),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  /// Troca logo no começo, na ida e na volta: os textos das duas telas quase não se
  /// misturam.
  late CurvedAnimation _opacity = _fade();

  CurvedAnimation _fade() => CurvedAnimation(
    parent: widget.animation,
    curve: const Interval(0, .4),
    reverseCurve: const Interval(.6, 1),
  );

  @override
  void didUpdateWidget(_FadeUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation == widget.animation) return;
    _opacity.dispose();
    _opacity = _fade();
  }

  @override
  void dispose() {
    _opacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: widget.animation.drive(_offset),
        child: widget.child,
      ),
    );
  }
}

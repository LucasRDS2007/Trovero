import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';

/// Move a barra de baixo até a área escolhida.
///
/// Fica em volta do app inteiro: cada tela desenha a própria barra, e todas
/// precisam estar no mesmo ponto do movimento.
class HomeTabMotion extends StatefulWidget {
  const HomeTabMotion({super.key, required this.child});

  final Widget child;

  static const Duration duration = Duration(milliseconds: 300);
  static const Curve curve = Curves.easeOutCubic;

  /// Posição entre as áreas: 0 na primeira, 0.5 no meio do caminho até a segunda.
  static Animation<double> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Position>()!.motion._position;

  @override
  State<HomeTabMotion> createState() => _HomeTabMotionState();
}

class _HomeTabMotionState extends State<HomeTabMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _position;
  late HomeTab _tab;

  @override
  void initState() {
    super.initState();
    _tab = context.read<HomeController>().tab;
    _position = AnimationController.unbounded(
      vsync: this,
      value: _tab.index.toDouble(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tab = context.watch<HomeController>().tab;
    if (tab == _tab) return;
    _tab = tab;
    _position.animateTo(
      tab.index.toDouble(),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : HomeTabMotion.duration,
      curve: HomeTabMotion.curve,
    );
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _Position(motion: this, child: widget.child);
}

class _Position extends InheritedWidget {
  const _Position({required this.motion, required super.child});

  final _HomeTabMotionState motion;

  @override
  bool updateShouldNotify(_Position oldWidget) => motion != oldWidget.motion;
}

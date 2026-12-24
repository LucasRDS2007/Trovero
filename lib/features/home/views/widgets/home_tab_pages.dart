import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/home/views/widgets/home_tab_motion.dart';

/// As áreas do app lado a lado. A troca é só pela barra de baixo: deslizar o dedo
/// atrapalharia o gesto de voltar do Android.
class HomeTabPages extends StatefulWidget {
  const HomeTabPages({super.key, required this.children});

  /// Uma para cada [HomeTab], na mesma ordem.
  final List<Widget> children;

  @override
  State<HomeTabPages> createState() => _HomeTabPagesState();
}

class _HomeTabPagesState extends State<HomeTabPages> {
  late final HomeController _home = context.read<HomeController>();
  late final PageController _pages = PageController(
    initialPage: _home.tab.index,
  );

  @override
  void initState() {
    super.initState();
    _home.addListener(_showTab);
  }

  @override
  void dispose() {
    _home.removeListener(_showTab);
    _pages.dispose();
    super.dispose();
  }

  void _showTab() {
    final index = _home.tab.index;
    if (!_pages.hasClients) return;

    FocusManager.instance.primaryFocus?.unfocus();
    // Com outra tela por cima, a área já aparece pronta quando ela fechar.
    final isVisible = ModalRoute.of(context)?.isCurrent ?? true;
    if (isVisible && !MediaQuery.disableAnimationsOf(context)) {
      _pages.animateToPage(
        index,
        duration: HomeTabMotion.duration,
        curve: HomeTabMotion.curve,
      );
    } else {
      _pages.jumpToPage(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _pages,
      physics: const NeverScrollableScrollPhysics(),
      children: [for (final child in widget.children) _KeepAlive(child: child)],
    );
  }
}

/// Guarda a posição da lista e a busca de uma área enquanto outra aparece.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

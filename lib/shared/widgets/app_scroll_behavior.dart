import 'package:flutter/material.dart';

/// Como as listas do app se comportam ao serem puxadas além do fim: a lista
/// acompanha o dedo e volta.
///
/// O efeito padrão do Android estica a tela com um filtro, e os recortes das fotos
/// (faixas e círculos) vazam nele.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

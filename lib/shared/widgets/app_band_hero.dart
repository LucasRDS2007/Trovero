import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_flight.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_header.dart';

/// Liga uma faixa ao topo da tela que ela abre: a faixa cresce até virar o topo e,
/// ao voltar, encolhe até o lugar dela.
///
/// Use o mesmo [id] nos dois lados. A `AppBandList` já faz isso com o `id` de cada
/// faixa; na tela aberta, envolva o `AppHeader`.
class AppBandHero extends StatelessWidget {
  const AppBandHero.band({
    super.key,
    required this.id,
    required AppBand this.child,
  });

  const AppBandHero.header({
    super.key,
    required this.id,
    required AppHeader this.child,
  });

  /// Id do registro mostrado.
  final String id;
  final Widget child;

  static final ValueNotifier<bool> _isEnabled = ValueNotifier(true);

  /// Navega sem a passagem, quando ela não faria sentido: ao excluir, ou ao fechar
  /// mais de uma tela.
  static void skip(VoidCallback navigate) {
    _isEnabled.value = false;
    navigate();
    // Depois de o Flutter decidir o que passa de uma tela para a outra.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _isEnabled.value = true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hero = Hero(
      tag: (AppBandHero, id),
      createRectTween: (begin, end) => RectTween(begin: begin, end: end),
      flightShuttleBuilder: _buildFlight,
      child: child,
    );
    if (child is AppBand) return hero;

    // Só o topo se desliga: a faixa precisa participar para reaparecer na lista.
    return ValueListenableBuilder(
      valueListenable: _isEnabled,
      builder: (context, isEnabled, hero) =>
          HeroMode(enabled: isEnabled, child: hero!),
      child: hero,
    );
  }

  static Widget _buildFlight(
    BuildContext context,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext from,
    BuildContext to,
  ) {
    final (band, header) = direction == HeroFlightDirection.push
        ? (from, to)
        : (to, from);
    return AppBandFlight(
      animation: animation,
      band: (band.widget as Hero).child as AppBand,
      bandSize: (band.findRenderObject()! as RenderBox).size,
      bandTitle: _titleIn(band),
      header: (header.widget as Hero).child as AppHeader,
      headerSize: (header.findRenderObject()! as RenderBox).size,
      headerTitle: _titleIn(header),
    );
  }

  /// O título como está na tela, para ele partir do lugar certo.
  static FlightTitle _titleIn(BuildContext hero) {
    final box = hero.findRenderObject()! as RenderBox;
    final title = _find<RenderMetaData>(
      box,
      (object) => object.metaData is AppFittedTitle,
    )!;
    return (
      widget: title.metaData as AppFittedTitle,
      rect: title.localToGlobal(Offset.zero, ancestor: box) & title.size,
      fontSize: _find<RenderParagraph>(title)!.text.style!.fontSize!,
    );
  }

  static T? _find<T extends RenderObject>(
    RenderObject parent, [
    bool Function(T object)? test,
  ]) {
    T? found;
    parent.visitChildren((child) {
      if (found != null) return;
      found = child is T && (test?.call(child) ?? true)
          ? child
          : _find(child, test);
    });
    return found;
  }
}

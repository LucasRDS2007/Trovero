import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_facet_plate.dart';

/// Botão de adicionar sobre uma lista rolável, acima da barra de baixo. Ao descer
/// a lista, fica só o "+"; ao subir, o nome volta.
class AppFloatingButton extends StatefulWidget {
  const AppFloatingButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.child,
  });

  final String label;
  final VoidCallback onPressed;

  /// A lista, que ocupa a tela toda.
  final Widget child;

  /// Espaço que o conteúdo rolável deve deixar no fim para não ficar coberto
  /// pelo botão e pela barra de baixo.
  static double clearanceOf(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom + AppFacetPlate.height + AppSizes.lg;

  @override
  State<AppFloatingButton> createState() => _AppFloatingButtonState();
}

class _AppFloatingButtonState extends State<AppFloatingButton> {
  bool _isExpanded = true;

  /// Quanto a lista já andou no mesmo sentido.
  double _travel = 0;

  /// Um toque leve na lista não muda o botão.
  static const double _minTravel = 32;

  void _expand(bool value) {
    if (value != _isExpanded) setState(() => _isExpanded = value);
  }

  bool _onScroll(ScrollUpdateNotification notification) {
    final metrics = notification.metrics;
    // Puxada além do fim, a lista volta sozinha: não é a pessoa rolando.
    if (metrics.axis != Axis.vertical || metrics.outOfRange) return false;

    final delta = notification.scrollDelta ?? 0;
    if (delta * _travel < 0) _travel = 0;
    _travel += delta;
    if (_travel.abs() >= _minTravel) _expand(_travel < 0);
    return false;
  }

  /// A lista pode encolher até caber na tela, e aí não haveria como subir.
  bool _onResize(ScrollMetricsNotification notification) {
    if (notification.metrics.axis == Axis.vertical &&
        notification.metrics.maxScrollExtent <= 0) {
      _expand(true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: _onResize,
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: _onScroll,
              child: widget.child,
            ),
          ),
        ),
        Positioned(
          right: AppSizes.lg,
          bottom: MediaQuery.paddingOf(context).bottom + AppSizes.lg,
          child: _button(context),
        ),
      ],
    );
  }

  Widget _button(BuildContext context) {
    final colors = AppColors.of(context);

    return Semantics(
      container: true,
      button: true,
      label: widget.label,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: AppFacetPlate(
        icon: LucideIcons.plus,
        color: colors.primary,
        facetColor: Color.lerp(colors.primary, colors.onPrimary, .16)!,
        iconColor: colors.onPrimary,
        onTap: widget.onPressed,
        child: TweenAnimationBuilder(
          tween: Tween<double>(end: _isExpanded ? 1 : 0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppFacetPlate.foldDuration,
          curve: AppFacetPlate.foldCurve,
          builder: (context, openness, child) =>
              AppFacetFold(openness: openness, child: child!),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.md,
              0,
              AppSizes.page,
              0,
            ),
            child: Text(
              widget.label,
              maxLines: 1,
              softWrap: false,
              style: Theme.of(context).textTheme.labelMedium!.copyWith(
                color: colors.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

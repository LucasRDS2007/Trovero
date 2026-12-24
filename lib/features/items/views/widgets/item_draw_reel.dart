import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/items/controllers/item_draw_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_content.dart';

/// As faixas dos [items] passam como em uma roleta e param no sorteado, que cresce
/// enquanto as vizinhas somem. Um toque no caminho pula para o fim.
class ItemDrawReel extends StatefulWidget {
  const ItemDrawReel({
    super.key,
    required this.items,
    required this.winnerIndex,
    required this.duration,
    required this.reveal,
    required this.onTap,
  });

  final List<Item> items;
  final int winnerIndex;
  final Duration duration;

  /// Começa quando as faixas param.
  final AnimationController reveal;

  /// Toque no sorteado.
  final VoidCallback onTap;

  @override
  State<ItemDrawReel> createState() => _ItemDrawReelState();
}

class _ItemDrawReelState extends State<ItemDrawReel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addStatusListener(_onSpinStatus);

  /// Sai depressa e desacelera bastante no fim.
  static const Curve _curve = Cubic(.2, .55, .12, 1);

  /// Quanto o sorteado cresce na altura.
  static const double _growth = 84;

  static const int _titleLines = 2;

  late List<BandColors> _colors;

  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _spin.value = 1;
    } else {
      _spin.forward();
    }
  }

  void _onSpinStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    HapticFeedback.mediumImpact();
    widget.reveal.forward();
  }

  void _skip() {
    if (_spin.isAnimating) {
      _spin.animateTo(1, duration: const Duration(milliseconds: 250));
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _colors = _colorsOf(context.read());
    final height = math.max(
      AppBandContent.bandHeightOf(context, titleLines: _titleLines),
      AppBand.photoHeight,
    );
    final step = height - AppBand.slant;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _skip,
      child: ClipPath(
        clipper: const _ReelClipper(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final space = constraints.maxHeight - height;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: IgnorePointer(
                      child: FadeTransition(
                        opacity: ReverseAnimation(widget.reveal),
                        child: _passing(space, height, step),
                      ),
                    ),
                  ),
                ),
                _winner(space, height),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Todas as faixas, em uma tira só que desliza.
  Widget _passing(double space, double height, double step) {
    const start = ItemDrawController.margin;
    return AnimatedBuilder(
      animation: _spin,
      builder: (context, child) {
        final position =
            start +
            (widget.winnerIndex - start) * _curve.transform(_spin.value);
        return Transform.translate(
          offset: Offset(0, space / 2 - position * step),
          child: child,
        );
      },
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: double.infinity,
        child: SizedBox(
          height: step * widget.items.length + AppBand.slant,
          child: Stack(
            children: [
              for (final (index, _) in widget.items.indexed)
                Positioned(
                  top: index * step,
                  left: 0,
                  right: 0,
                  height: height,
                  child: _band(index),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// O sorteado, por cima da faixa dele. Já existe durante a volta, sem aparecer, para
  /// a foto estar pronta.
  Widget _winner(double space, double height) {
    return AnimatedBuilder(
      animation: widget.reveal,
      builder: (context, child) {
        final reveal = Curves.easeOutCubic.transform(widget.reveal.value);
        final growth = space.clamp(0.0, _growth) * reveal;
        return Positioned(
          top: (space - growth) / 2,
          left: 0,
          right: 0,
          height: height + growth,
          child: Visibility(
            visible: reveal > 0,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: child!,
          ),
        );
      },
      child: _band(widget.winnerIndex, isWinner: true),
    );
  }

  /// Vizinhas da mesma cor mudam um pouco o tom.
  List<BandColors> _colorsOf(CategoriesController categories) {
    final colors = <BandColors>[];
    for (final item in widget.items) {
      colors.add(
        CategoryColor.mainBandOf(context, [
          categories.colorOf(item),
        ], previous: colors.lastOrNull),
      );
    }
    return colors;
  }

  Widget _band(int index, {bool isWinner = false}) {
    final item = widget.items[index];
    final colors = _colors[index];
    final category = context
        .read<CategoriesController>()
        .byId(item.categoryId)
        ?.category;

    return AppBand(
      index: index,
      color: colors.base,
      facetColor: colors.facet,
      photo: item.photo,
      hasDivider: !isWinner,
      closed: isWinner,
      onTap: isWinner ? widget.onTap : null,
      child: AppBandContent(
        icon: CategoryIcon.fromKey(category?.iconKey).data,
        title: item.name,
        titleLines: _titleLines,
        subtitle: category?.name ?? item.withoutCategoryLabelIn(context.l10n),
        ink: colors.ink,
      ),
    );
  }
}

/// Corta em cima com a inclinação das faixas. Embaixo não corta: elas passam por trás
/// dos botões até o fim da tela.
class _ReelClipper extends CustomClipper<Path> {
  const _ReelClipper();

  @override
  Path getClip(Size size) {
    const bottom = 10000.0;
    return Path()..addPolygon([
      const Offset(0, AppBand.slant),
      Offset(size.width, 0),
      Offset(size.width, bottom),
      const Offset(0, bottom),
    ], true);
  }

  @override
  bool shouldReclip(_ReelClipper oldClipper) => false;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/items/controllers/item_draw_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/widgets/item_draw_winner.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/theme/category_icon.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_content.dart';

/// As faixas dos [items] passam como em uma roleta e param no sorteado, que se abre
/// enquanto as vizinhas somem.
class ItemDrawReel extends StatefulWidget {
  const ItemDrawReel({
    super.key,
    required this.items,
    required this.winnerIndex,
    required this.hasNearMiss,
    required this.spin,
    required this.reveal,
    required this.onTap,
  });

  final List<Item> items;
  final int winnerIndex;

  /// Quase para no anterior e escorrega para o sorteado.
  final bool hasNearMiss;

  /// A volta das faixas.
  final Animation<double> spin;

  /// Começa quando as faixas param.
  final Animation<double> reveal;

  /// Toque no sorteado.
  final VoidCallback onTap;

  @override
  State<ItemDrawReel> createState() => _ItemDrawReelState();
}

class _ItemDrawReelState extends State<ItemDrawReel> {
  /// Sai depressa e desacelera bastante no fim.
  static const Curve _curve = Cubic(.2, .55, .12, 1);

  /// Em que momento a roleta escorrega, e quanto falta para o sorteado.
  static const double _slipStart = .7;
  static const double _slip = .85;

  static const int _titleLines = 2;

  static final Animatable<double> _leaves = Tween<double>(
    begin: 1,
    end: 0,
  ).chain(CurveTween(curve: const Interval(0, .25)));

  /// Intervalo mínimo entre as vibrações, para não virar um zumbido.
  static const Duration _tickGap = Duration(milliseconds: 55);

  final Stopwatch _sinceTick = Stopwatch()..start();
  late int _centered = _position.round();

  late List<BandColors> _colors;

  @override
  void initState() {
    super.initState();
    widget.spin.addListener(_tick);
  }

  @override
  void dispose() {
    widget.spin.removeListener(_tick);
    super.dispose();
  }

  /// Qual item está no centro. A parte quebrada é a passagem para o seguinte.
  double get _position {
    const start = ItemDrawController.margin;
    final distance = (widget.winnerIndex - start).toDouble();
    final t = widget.spin.value;
    if (!widget.hasNearMiss) return start + distance * _curve.transform(t);
    if (t < _slipStart) {
      return start + (distance - _slip) * _curve.transform(t / _slipStart);
    }
    final slipping = (t - _slipStart) / (1 - _slipStart);
    return start +
        distance -
        _slip * (1 - Curves.easeInOutCubic.transform(slipping));
  }

  /// Uma vibração leve a cada faixa que passa pelo centro.
  void _tick() {
    final centered = _position.round();
    if (centered == _centered) return;
    _centered = centered;
    if (_sinceTick.elapsed < _tickGap) return;
    _sinceTick.reset();
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    _colors = _colorsOf(context.read());
    final height = math.max(
      AppBandContent.bandHeightOf(context, titleLines: _titleLines),
      AppBand.photoHeight,
    );
    final step = height - AppBand.slant;

    return LayoutBuilder(
      builder: (context, constraints) {
        final space = constraints.maxHeight - height;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: FadeTransition(
                    opacity: widget.reveal.drive(_leaves),
                    child: ClipPath(
                      clipper: const _ReelClipper(),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(child: _passing(space, height, step)),
                          ..._shades(context, space, height),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(child: _winner(context, height)),
          ],
        );
      },
    );
  }

  /// Todas as faixas, em uma tira só que desliza.
  Widget _passing(double space, double height, double step) {
    return AnimatedBuilder(
      animation: widget.spin,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, space / 2 - _position * step),
        child: child,
      ),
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

  /// Escurecem o que não está no centro, para o olho ficar na faixa que importa.
  List<Widget> _shades(BuildContext context, double space, double height) {
    final color = AppColors.of(context).background;
    Widget shade(Alignment begin, Alignment end) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors: [color.withValues(alpha: 0), color.withValues(alpha: .85)],
        ),
      ),
    );
    return [
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: math.max(0, space / 2),
        child: shade(Alignment.bottomCenter, Alignment.topCenter),
      ),
      Positioned(
        top: space / 2 + height,
        left: 0,
        right: 0,
        // Vai até o fim da tela, por trás dos botões.
        height: MediaQuery.sizeOf(context).height,
        child: shade(Alignment.topCenter, Alignment.center),
      ),
    ];
  }

  Widget _winner(BuildContext context, double height) {
    final item = widget.items[widget.winnerIndex];
    final categories = context.read<CategoriesController>();
    final category = categories.byId(item.categoryId)?.category;

    return ItemDrawWinner(
      reveal: widget.reveal,
      band: _band(widget.winnerIndex),
      bandHeight: height,
      colors: _colors[widget.winnerIndex],
      gemColor: CategoryColor.gemOf(context, categories.colorOf(item)),
      icon: CategoryIcon.fromKey(category?.iconKey).data,
      title: item.name,
      subtitle: category?.name ?? item.withoutCategoryLabelIn(context.l10n),
      onTap: widget.onTap,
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

  AppBand _band(int index) {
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
      hasDivider: true,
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

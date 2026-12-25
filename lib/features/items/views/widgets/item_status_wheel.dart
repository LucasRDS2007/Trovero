import 'package:trovero/l10n/l10n.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Meia-lua com as três pedras de status, por cima da tela escurecida.
///
/// Elas ficam em pé, à direita do dedo, ou à esquerda quando falta espaço.
///
/// Com o dedo na tela, só o nome da pedra apontada aparece. Quem solta sem
/// arrastar vê os três nomes e escolhe com um toque.
///
/// É aberta pela `ItemStatusArea`.
class ItemStatusWheel extends StatefulWidget {
  const ItemStatusWheel({
    super.key,
    required this.anchor,
    required this.current,
    required this.onSelected,
    required this.onClosed,
    this.names,
    this.isHeld = false,
  });

  /// Onde a pessoa tocou.
  final Offset anchor;
  final ItemStatus current;

  /// Nomes dos status na categoria (ver [ItemStatus.nameIn]).
  final List<String>? names;

  /// O dedo ainda está na tela (ver [ItemStatusWheelState.track]).
  final bool isHeld;
  final ValueChanged<ItemStatus> onSelected;

  /// Chamado no fim da animação de fechar.
  final VoidCallback onClosed;

  @override
  State<ItemStatusWheel> createState() => ItemStatusWheelState();
}

class ItemStatusWheelState extends State<ItemStatusWheel>
    with SingleTickerProviderStateMixin {
  /// Distância entre o dedo e as pedras.
  static const double _radius = 108;

  /// Ângulo entre uma pedra e a seguinte.
  static const double _spread = 60 * math.pi / 180;
  static const double _stone = 60;
  static const double _hoverScale = 1.25;

  /// Até onde uma pedra percebe o dedo. Menor que a distância até ele no começo.
  static const double _reach = 52;

  /// Quanto o dedo precisa andar para não ser só um tremor.
  static const double _slop = 18;

  static const double _nameGap = 10;

  /// Distância mínima até as bordas da tela.
  static const double _margin = 8;

  /// Espaço para o nome da pedra apontada.
  static const double _labelHeight = 44;

  /// Do dedo até o lado de fora da pedra do meio.
  static const double _width = _radius + _stone * _hoverScale / 2 + _margin;

  /// Do meio até o alto do nome e até o fim do nome da última pedra.
  static final double _heightAbove =
      _radius * math.sin(_spread) +
      _stone * _hoverScale / 2 +
      _nameGap +
      _labelHeight;
  static final double _heightBelow =
      _radius * math.sin(_spread) + _stone / 2 + _nameHeight;

  /// Nome embaixo de uma pedra, com a folga.
  static const double _nameHeight = 32;

  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    reverseDuration: const Duration(milliseconds: 140),
  );
  late final Animation<double> _opening = CurvedAnimation(
    parent: _animation,
    curve: Curves.easeOutBack,
    reverseCurve: Curves.easeIn,
  );

  late bool _isHeld = widget.isHeld;
  bool _hasMoved = false;
  bool _isClosing = false;
  ItemStatus? _pointed;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isClosing) return;
    MediaQuery.disableAnimationsOf(context)
        ? _animation.value = 1
        : _animation.forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  /// Vira para a esquerda quando falta espaço à direita.
  bool get _opensLeft =>
      widget.anchor.dx + _width > MediaQuery.sizeOf(context).width;

  /// Altura da pedra do meio: a do dedo, sem passar do alto nem do pé da tela.
  double get _middle {
    final insets = MediaQuery.paddingOf(context);
    final top = insets.top + _heightAbove;
    final bottom =
        MediaQuery.sizeOf(context).height - insets.bottom - _heightBelow;
    return bottom < top ? top : widget.anchor.dy.clamp(top, bottom);
  }

  Offset _centerOf(ItemStatus status) {
    final angle = (ItemStatus.defaults.indexOf(status) - 1) * _spread;
    final side = _radius * math.cos(angle);
    return Offset(
      widget.anchor.dx + (_opensLeft ? -side : side),
      _middle + _radius * math.sin(angle),
    );
  }

  /// Acompanha o dedo em [position], na tela.
  void track(Offset position) {
    if (_isClosing || !_isHeld) return;
    final finger = (context.findRenderObject()! as RenderBox).globalToLocal(
      position,
    );
    _hasMoved |= (finger - widget.anchor).distance > _slop;

    double distanceTo(ItemStatus status) =>
        (_centerOf(status) - finger).distance;
    final nearest = ItemStatus.defaults.reduce(
      (a, b) => distanceTo(a) <= distanceTo(b) ? a : b,
    );
    final pointed = distanceTo(nearest) <= _reach ? nearest : null;
    if (pointed == _pointed) return;
    if (pointed != null) HapticFeedback.selectionClick();
    setState(() => _pointed = pointed);
  }

  /// O dedo saiu da tela.
  void release() {
    if (_isClosing || !_isHeld) return;
    if (_pointed case final status?) {
      _select(status);
    } else if (_hasMoved) {
      close();
    } else {
      setState(() => _isHeld = false);
    }
  }

  void _select(ItemStatus status) {
    if (_isClosing) return;
    close();
    widget.onSelected(status);
  }

  Future<void> close() async {
    if (_isClosing) return;
    setState(() => _isClosing = true);
    if (!MediaQuery.disableAnimationsOf(context)) {
      // Interrompida se a lista sair da tela antes do fim.
      await _animation.reverse().orCancel.catchError((_) {});
    }
    if (mounted) widget.onClosed();
  }

  @override
  Widget build(BuildContext context) {
    return BlockSemantics(
      child: IgnorePointer(
        ignoring: _isClosing,
        child: Material(
          type: MaterialType.transparency,
          child: AnimatedBuilder(
            animation: _opening,
            builder: (context, _) => Stack(
              children: [
                Positioned.fill(child: _scrim(context)),
                for (final status in ItemStatus.defaults) ...[
                  _positionedStone(context, status),
                  if (!_isHeld) _name(context, status),
                ],
                if (_isHeld) _label(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double get _opacity => _opening.value.clamp(0, 1);

  Widget _scrim(BuildContext context) {
    final scrim = AppColors.of(context).scrim;
    return Semantics(
      button: true,
      label: context.l10n.close,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: close,
        child: ColoredBox(color: scrim.withValues(alpha: scrim.a * _opacity)),
      ),
    );
  }

  Widget _positionedStone(BuildContext context, ItemStatus status) {
    // As pedras saem de onde a pessoa tocou.
    final center = Offset.lerp(
      widget.anchor,
      _centerOf(status),
      _opening.value,
    )!;
    return Positioned(
      left: center.dx - _stone / 2,
      top: center.dy - _stone / 2,
      width: _stone,
      height: _stone,
      child: Opacity(opacity: _opacity, child: _stoneButton(context, status)),
    );
  }

  Widget _stoneButton(BuildContext context, ItemStatus status) {
    final colors = AppColors.of(context);
    final isPointed = _pointed == status;
    final isCurrent = widget.current == status;

    return Semantics(
      container: true,
      button: true,
      selected: isCurrent,
      label: status.nameIn(context.l10n, widget.names),
      child: AnimatedScale(
        scale: isPointed ? _hoverScale : 1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Material(
          color: isPointed ? colors.primary : colors.surface,
          shape: CircleBorder(
            side: isCurrent
                ? BorderSide(color: colors.focus, width: 3)
                : BorderSide(color: colors.border, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _select(status),
            child: Center(
              child: ItemStatusIcon(
                status: status,
                color: isPointed ? colors.onPrimary : colors.textPrimary,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Nome embaixo de cada pedra, quando a escolha é por toque.
  Widget _name(BuildContext context, ItemStatus status) {
    final center = _centerOf(status);
    return _centeredAt(
      center.dx,
      top: center.dy + _stone / 2 + 4,
      child: GestureDetector(
        // O leitor de tela usa a pedra.
        excludeFromSemantics: true,
        onTap: () => _select(status),
        child: _pill(
          context,
          status,
          style: Theme.of(
            context,
          ).textTheme.titleSmall!.copyWith(fontSize: 13, height: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        ),
      ),
    );
  }

  /// Nome da pedra apontada ou, antes disso, do status atual. Fica acima de todas,
  /// longe da mão.
  Widget _label(BuildContext context) {
    return _centeredAt(
      _centerOf(ItemStatus.defaults.first).dx,
      top: _middle - _heightAbove,
      child: _pill(
        context,
        _pointed ?? widget.current,
        style: Theme.of(context).textTheme.titleMedium!,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
    );
  }

  /// Centraliza o [child] em [x], sem sair pelos lados da tela.
  Widget _centeredAt(double x, {required double top, required Widget child}) {
    return Positioned.fill(
      child: CustomSingleChildLayout(
        delegate: _CenteredAt(Offset(x, top), _margin),
        child: child,
      ),
    );
  }

  Widget _pill(
    BuildContext context,
    ItemStatus status, {
    required TextStyle style,
    required EdgeInsets padding,
  }) {
    final colors = AppColors.of(context);
    return ExcludeSemantics(
      child: Opacity(
        opacity: _opacity,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSizes.lg),
            ),
            child: Padding(
              padding: padding,
              child: Text(
                status.nameIn(context.l10n, widget.names),
                // O espaço entre as pedras é fixo.
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CenteredAt extends SingleChildLayoutDelegate {
  const _CenteredAt(this.topCenter, this.margin);

  final Offset topCenter;
  final double margin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(EdgeInsets.symmetric(horizontal: margin));

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (topCenter.dx - childSize.width / 2).clamp(
      margin,
      size.width - childSize.width - margin,
    ),
    topCenter.dy,
  );

  @override
  bool shouldRelayout(_CenteredAt old) =>
      old.topCenter != topCenter || old.margin != margin;
}

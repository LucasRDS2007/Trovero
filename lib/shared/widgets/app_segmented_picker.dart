import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Opção do [AppSegmentedPicker]. O ícone recebe a cor e o tamanho a usar.
typedef AppSegment<T> = ({
  T value,
  String label,
  Widget Function(Color color, double size) icon,
});

/// Escolha entre poucas opções, lado a lado.
///
/// Se não couberem, primeiro somem os ícones; com fonte muito grande, as opções
/// ficam uma embaixo da outra.
class AppSegmentedPicker<T> extends StatelessWidget {
  const AppSegmentedPicker({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.color,
    this.onColor,
  });

  final List<AppSegment<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// Cor da opção escolhida e do texto das outras. Sem ela, usa a do app.
  final Color? color;

  /// Texto sobre [color].
  final Color? onColor;

  static const double _padding = 4;
  static const double _iconSize = 17;
  static const double _textMargin = 6;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600);

    return LayoutBuilder(
      builder: (context, constraints) {
        final optionWidth =
            (constraints.maxWidth - 2 * _padding) / options.length;
        final textWidth = _widestLabel(context, style) + 2 * _textMargin;
        final isRow = textWidth <= optionWidth;
        final showIcon =
            !isRow || textWidth + _iconSize + AppSizes.xs <= optionWidth;

        final children = [
          for (final option in options)
            _option(context, option, style, showIcon: showIcon),
        ];

        return Material(
          color: AppColors.of(context).surface,
          borderRadius: BorderRadius.circular(28),
          child: Padding(
            padding: const EdgeInsets.all(_padding),
            child: isRow
                ? Row(children: [for (final c in children) Expanded(child: c)])
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
          ),
        );
      },
    );
  }

  double _widestLabel(BuildContext context, TextStyle style) {
    var widest = 0.0;
    for (final option in options) {
      final painter = TextPainter(
        text: TextSpan(text: option.label, style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    return widest;
  }

  Widget _option(
    BuildContext context,
    AppSegment<T> option,
    TextStyle style, {
    required bool showIcon,
  }) {
    final colors = AppColors.of(context);
    final isSelected = option.value == selected;
    final background = color ?? colors.primary;
    final foreground = isSelected
        ? onColor ?? colors.onPrimary
        : color ?? colors.textPrimary;

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () => onSelected(option.value),
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          decoration: ShapeDecoration(
            color: isSelected ? background : background.withValues(alpha: 0),
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSizes.xs,
            children: [
              if (showIcon) option.icon(foreground, _iconSize),
              Flexible(
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

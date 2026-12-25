import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/features/home/views/widgets/home_tab_icon.dart';
import 'package:trovero/features/home/views/widgets/home_tab_motion.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';

/// Barra de baixo com as três áreas do app. Uma faceta desliza até a área
/// escolhida.
///
/// Pode ficar também em telas abertas por cima da `HomePage`: tocar em uma área
/// volta para ela. Entre telas que têm a barra, ela fica parada.
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({super.key});

  /// Quanto o topo sobe da esquerda para a direita. Com 0, fica reto.
  static const double _slant = 14;

  static String _labelOf(AppLocalizations l10n, HomeTab tab) => switch (tab) {
    HomeTab.categories => l10n.categories,
    HomeTab.collections => l10n.collections,
    HomeTab.profile => l10n.profile,
  };

  void _open(BuildContext context, HomeTab tab) {
    context.read<HomeController>().select(tab);
    // Nem sempre a faixa que abriu esta tela está na área escolhida.
    AppBandHero.skip(
      () => Navigator.popUntil(context, ModalRoute.withName(HomePage.route)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final position = HomeTabMotion.of(context);

    return Hero(
      // A mesma barra nas duas telas: voa de um lugar para o mesmo lugar.
      tag: HomeBottomBar,
      transitionOnUserGestures: true,
      child: ClipPath(
        clipper: const _SlantedTop(_slant),
        child: ColoredBox(
          color: colors.surface,
          child: CustomPaint(
            painter: _MarkerPainter(
              position,
              colors.secondary,
              colors.background,
            ),
            child: Padding(
              padding: EdgeInsets.only(
                top: _slant,
                bottom: math.max(
                  AppSizes.md,
                  MediaQuery.viewPaddingOf(context).bottom,
                ),
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  // Fonte muito grande não caberia em três colunas.
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: Material(
                      type: MaterialType.transparency,
                      child: AnimatedBuilder(
                        animation: position,
                        builder: (context, _) => Row(
                          children: [
                            for (final tab in HomeTab.values)
                              Expanded(
                                child: _tab(context, tab, position.value),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, HomeTab tab, double position) {
    final colors = AppColors.of(context);
    final isSelected = context.read<HomeController>().tab == tab;
    final selection = (1 - (position - tab.index).abs()).clamp(0.0, 1.0);

    return Semantics(
      key: ValueKey(tab),
      container: true,
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () => _open(context, tab),
        // A faceta já responde ao toque; o destaque padrão seria um quadrado.
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              HomeTabIcon(
                tab: tab,
                selection: selection,
                color: colors.textSecondary,
                selectedColor: colors.onSecondary,
                background: colors.secondary,
              ),
              Text(
                _labelOf(context.l10n, tab),
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  fontSize: 13,
                  fontWeight: selection > .5
                      ? FontWeight.w600
                      : FontWeight.w500,
                  color: Color.lerp(
                    colors.textSecondary,
                    colors.onSecondary,
                    selection,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlantedTop extends CustomClipper<Path> {
  const _SlantedTop(this.slant);

  final double slant;

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, slant)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_SlantedTop oldClipper) => oldClipper.slant != slant;
}

/// A faceta atrás da área escolhida. A cada área, ela inclina para um lado.
class _MarkerPainter extends CustomPainter {
  const _MarkerPainter(this.position, this.color, this.line)
    : super(repaint: position);

  final Animation<double> position;
  final Color color;

  /// Linha sutil no topo, como entre as faixas: a cor de uma faixa pode ser igual
  /// à da faceta.
  final Color line;

  static const double _lean = 9;

  @override
  void paint(Canvas canvas, Size size) {
    final width = math.min(size.width, AppSizes.maxContentWidth);
    final tab = width / HomeTab.values.length;
    final center = (size.width - width) / 2 + tab * (position.value + .5);
    final lean = _lean * math.cos(position.value * math.pi);
    // Nas pontas, vai até a borda da tela, sem fresta.
    final left = center - tab / 2 - 2 * _lean * math.max(0, 1 - position.value);
    final right =
        center + tab / 2 + 2 * _lean * math.max(0, position.value - 1);

    canvas.drawPath(
      Path()
        ..moveTo(left + lean, 0)
        ..lineTo(right + lean, 0)
        ..lineTo(right - lean, size.height)
        ..lineTo(left - lean, size.height)
        ..close(),
      Paint()..color = color,
    );
    canvas.drawLine(
      const Offset(0, HomeBottomBar._slant),
      Offset(size.width, 0),
      Paint()
        ..color = line.withValues(alpha: .55)
        // Metade fica fora do corte da barra.
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_MarkerPainter oldDelegate) =>
      oldDelegate.position != position ||
      oldDelegate.color != color ||
      oldDelegate.line != line;
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/sync/controllers/sync_notice_controller.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Avisos da nuvem em volta do app inteiro: uma faixa fixa no topo enquanto há
/// um problema e um selo rápido quando algo acaba de ser salvo.
class SyncNotices extends StatefulWidget {
  const SyncNotices({super.key, required this.child});

  final Widget child;

  @override
  State<SyncNotices> createState() => _SyncNoticesState();
}

class _SyncNoticesState extends State<SyncNotices> {
  static const Duration _duration = Duration(milliseconds: 250);
  static const Duration _badgeIn = Duration(milliseconds: 500);
  static const Duration _badgeOut = Duration(milliseconds: 350);

  /// Continua na faixa enquanto ela se fecha.
  SyncProblem _lastProblem = SyncProblem.offline;

  @override
  Widget build(BuildContext context) {
    final notice = context.watch<SyncNoticeController>();
    final problem = notice.problem;
    if (problem != null) _lastProblem = problem;

    return Stack(
      children: [
        TweenAnimationBuilder(
          tween: Tween<double>(end: problem == null ? 0 : 1),
          duration: _duration,
          curve: Curves.easeOut,
          builder: (context, openness, child) =>
              _withBar(context, openness, child!),
          child: widget.child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: _badgeIn,
              reverseDuration: _badgeOut,
              switchInCurve: Curves.easeOutBack,
              // De trás para a frente: começa devagar e acelera para cima.
              switchOutCurve: Curves.easeOutCubic,
              transitionBuilder: _slideFromTop,
              child: notice.isSavedVisible
                  ? const _SavedBadge()
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }

  /// O selo desce de fora da tela, passa um pouco do lugar e volta.
  static Widget _slideFromTop(Widget child, Animation<double> animation) =>
      SlideTransition(
        position: animation.drive(
          Tween(begin: const Offset(0, -1), end: Offset.zero),
        ),
        child: ScaleTransition(
          scale: animation.drive(Tween(begin: .7, end: 1)),
          child: child,
        ),
      );

  /// A faixa empurra a tela para baixo, sem cobrir nada, e assume o espaço da
  /// hora e da bateria.
  Widget _withBar(BuildContext context, double openness, Widget child) {
    final media = MediaQuery.of(context);
    final isOpen = openness > 0;

    return ColoredBox(
      color: AppColors.of(context).background,
      child: Column(
        children: [
          SizedBox(height: isOpen ? media.padding.top : 0),
          ClipRect(
            child: Align(
              heightFactor: openness,
              child: isOpen ? _ProblemBar(_lastProblem) : null,
            ),
          ),
          Expanded(
            child: MediaQuery(
              data: isOpen ? media.removePadding(removeTop: true) : media,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProblemBar extends StatelessWidget {
  const _ProblemBar(this.problem);

  final SyncProblem problem;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (icon, text) = switch (problem) {
      SyncProblem.offline => (
        LucideIcons.wifiOff,
        'Sem conexão. Reconecte para sincronizar.',
      ),
      SyncProblem.cloudUnreachable => (
        LucideIcons.cloudOff,
        'A nuvem não respondeu. Vamos tentar de novo.',
      ),
    };

    return _NoticeContent(
      icon: icon,
      text: text,
      color: colors.warning,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.xl,
        vertical: AppSizes.sm,
      ),
    );
  }
}

class _SavedBadge extends StatelessWidget {
  const _SavedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      // Inclui a altura da hora, para o selo sair inteiro da tela ao subir.
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      alignment: Alignment.topCenter,
      child: _NoticeContent(
        icon: LucideIcons.cloudCheck,
        text: 'Salvo na nuvem',
        color: AppColors.of(context).success,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.xs / 2,
        ),
      ),
    );
  }
}

class _NoticeContent extends StatelessWidget {
  const _NoticeContent({
    required this.icon,
    required this.text,
    required this.color,
    required this.padding,
    this.shape,
  });

  final IconData icon;
  final String text;
  final Color color;
  final EdgeInsets padding;
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.of(context).background;

    return Semantics(
      liveRegion: true,
      child: Material(
        color: color,
        shape: shape,
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: shape == null ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSizes.xs,
            children: [
              Icon(icon, size: 18, color: ink),
              Flexible(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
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

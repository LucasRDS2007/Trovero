import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_facet_plate.dart';

/// Aviso rápido embaixo da tela, com uma ação opcional. Abre a partir do lugar do
/// `AppFloatingButton` e se recolhe até ele.
class AppNotice extends StatelessWidget {
  const AppNotice._(this.icon, this.message, this.actionLabel, this.onAction);

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Troca o aviso que estiver na tela. Recebe o [messenger], e não o contexto, para
  /// funcionar também depois que a tela fechou.
  static void show(
    ScaffoldMessengerState messenger, {
    required IconData icon,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 5),
  }) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        _NoticeBar(
          duration: duration,
          content: AppNotice._(icon, message, actionLabel, onAction),
        ),
        snackBarAnimationStyle: const AnimationStyle(
          duration: AppFacetPlate.foldDuration,
          reverseDuration: AppFacetPlate.foldDuration,
        ),
      );
  }

  void _act(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).hideCurrentSnackBar(reason: SnackBarClosedReason.action);
    onAction!();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = Theme.of(context).textTheme.labelMedium!;
    final animation = _NoticeAnimation.of(context);

    // Fonte muito grande não caberia ao lado da ação.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: LayoutBuilder(
        builder: (context, constraints) => AnimatedBuilder(
          animation: animation,
          builder: (context, child) => Align(
            alignment: Alignment.centerRight,
            heightFactor: 1,
            child: Opacity(
              // Só no começo, para trocar com o botão sem um corte seco.
              opacity: const Interval(0, .3).transform(animation.value),
              child: AppFacetPlate(
                icon: icon,
                // Contraste invertido, para se destacar das faixas.
                color: colors.textPrimary,
                facetColor: colors.secondary,
                iconColor: colors.onSecondary,
                child: AppFacetFold(
                  openness: AppFacetPlate.foldCurve.transform(animation.value),
                  child: child!,
                ),
              ),
            ),
          ),
          // Largura final desde o início: o texto não se rearruma no caminho.
          child: SizedBox(
            width: constraints.maxWidth - AppFacetPlate.facetWidth,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.md,
                      AppSizes.sm,
                      actionLabel == null ? AppSizes.xl : 0,
                      AppSizes.sm,
                    ),
                    child: Text(
                      message,
                      maxLines: actionLabel == null ? null : 2,
                      overflow: actionLabel == null
                          ? null
                          : TextOverflow.ellipsis,
                      style: style.copyWith(color: colors.background),
                    ),
                  ),
                ),
                if (actionLabel case final label?)
                  TextButton(
                    onPressed: () => _act(context),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.secondary,
                      minimumSize: const Size(0, AppFacetPlate.height),
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.md,
                        0,
                        AppSizes.xl,
                        0,
                      ),
                      shape: const RoundedRectangleBorder(),
                      textStyle: style.copyWith(fontWeight: FontWeight.w700),
                    ),
                    child: Text(label),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// O movimento padrão do Flutter apaga o aviso quase de uma vez. Este entrega a
/// animação ao conteúdo, que cuida dela.
class _NoticeBar extends SnackBar {
  const _NoticeBar({super.key, required super.content, required super.duration})
    : super(
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        // Um pouco mais largo que o botão, que não pode aparecer pelos lados.
        margin: const EdgeInsets.fromLTRB(
          AppSizes.sm,
          0,
          AppSizes.sm,
          AppSizes.lg,
        ),
        animation: kAlwaysCompleteAnimation,
      );

  @override
  SnackBar withAnimation(Animation<double> newAnimation, {Key? fallbackKey}) =>
      _NoticeBar(
        key: key ?? fallbackKey,
        duration: duration,
        content: _NoticeAnimation(animation: newAnimation, child: content),
      );
}

class _NoticeAnimation extends InheritedWidget {
  const _NoticeAnimation({required this.animation, required super.child});

  final Animation<double> animation;

  static Animation<double> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NoticeAnimation>()!.animation;

  @override
  bool updateShouldNotify(_NoticeAnimation oldWidget) =>
      oldWidget.animation != animation;
}

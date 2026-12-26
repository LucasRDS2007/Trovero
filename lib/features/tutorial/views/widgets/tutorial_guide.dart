import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/tutorial/controllers/tutorial_controller.dart';
import 'package:trovero/features/tutorial/models/training_records.dart';
import 'package:trovero/features/tutorial/models/tutorial_step.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_exit.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_progress.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_notice.dart';

/// Painel no topo do tutorial: em que parte a pessoa está e o que fazer agora. É amarelo,
/// como o contorno do alvo: nas telas do app, essa cor é sempre a do tutorial.
class TutorialGuide extends StatelessWidget {
  const TutorialGuide({super.key});

  static const double _maxTextScale = 1.15;

  @override
  Widget build(BuildContext context) {
    final colors = CategoryColor.bandOf(context, CategoryColor.yellow);
    final controller = context.watch<TutorialController>();

    // O texto já é grande: ampliado demais, não sobraria tela para o app.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: Builder(builder: (context) => _panel(context, controller, colors)),
    );
  }

  Widget _panel(
    BuildContext context,
    TutorialController controller,
    BandColors colors,
  ) {
    final step = controller.step;
    final isDone = step == TutorialStep.done;

    return DecoratedBox(
      decoration: BoxDecoration(
        // Duas cores com um corte inclinado, como uma faixa.
        gradient: LinearGradient(
          begin: const Alignment(-1, -.6),
          end: const Alignment(1, .6),
          stops: const [0, .72, .72, 1],
          colors: [colors.base, colors.base, colors.facet, colors.facet],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSizes.xl,
          MediaQuery.paddingOf(context).top + AppSizes.xs,
          AppSizes.sm,
          AppSizes.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TutorialProgress(
                  step: step.chapter,
                  count: TutorialStep.chapterCount,
                ),
                const Spacer(),
                Visibility(
                  visible: !isDone,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: TextButton(
                    onPressed: () => TutorialExit.leave(context),
                    style: TextButton.styleFrom(foregroundColor: colors.ink),
                    child: Text(context.l10n.tutorialSkip),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSizes.md,
                children: [
                  _message(
                    context,
                    action: step.actionIn(context.l10n, controller.name),
                    detail: step.detailIn(context.l10n),
                    ink: colors.ink,
                  ),
                  if (isDone) const _FinishButtons(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(
    BuildContext context, {
    required String action,
    required String detail,
    required Color ink,
  }) {
    final texts = Theme.of(context).textTheme;
    final actionStyle = texts.headlineSmall!.copyWith(color: ink);
    final detailStyle = texts.titleMedium!.copyWith(color: ink, height: 1.3);
    double lineHeight(TextStyle style) =>
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    // Com o teclado aberto, o formulário precisa do espaço.
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;

    return ConstrainedBox(
      // Para o app embaixo não mudar de tamanho a cada passo.
      constraints: BoxConstraints(
        minHeight: isTyping
            ? 0
            : lineHeight(actionStyle) +
                  AppSizes.xs +
                  lineHeight(detailStyle) * 2,
      ),
      child: Semantics(
        liveRegion: true,
        child: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topLeft,
            children: [...previous, ?current],
          ),
          child: Column(
            key: ValueKey((action, detail)),
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSizes.xs,
            children: [
              Text(
                action,
                style: actionStyle,
                // O nome que a pessoa deu pode ser comprido.
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (!isTyping) Text(detail, style: detailStyle),
            ],
          ),
        ),
      ),
    );
  }
}

/// O que fazer com o que foi criado no treino.
class _FinishButtons extends StatelessWidget {
  const _FinishButtons();

  Future<void> _keep(BuildContext context) async {
    final route = ModalRoute.of(context)!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.tutorialKept;
    final tutorial = context.read<TutorialController>();
    await context.read<TrainingRecords>().keep();
    // Um segundo toque não pode fechar também a tela de trás.
    if (!route.isCurrent) return;
    tutorial.logLeft(keeps: true);
    navigator.pop();
    AppNotice.show(messenger, icon: LucideIcons.gem, message: message);
  }

  @override
  Widget build(BuildContext context) {
    final colors = CategoryColor.bandOf(context, CategoryColor.yellow);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          color: colors.ink,
          onColor: colors.base,
          label: context.l10n.tutorialKeep,
          onPressed: () => _keep(context),
        ),
        TextButton(
          onPressed: () {
            context.read<TutorialController>().logLeft(keeps: false);
            Navigator.pop(context);
          },
          style: TextButton.styleFrom(
            foregroundColor: colors.ink,
            minimumSize: const Size.fromHeight(AppSizes.touchTarget),
          ),
          child: Text(context.l10n.tutorialDiscard),
        ),
      ],
    );
  }
}

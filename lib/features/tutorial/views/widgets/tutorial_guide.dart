import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/tutorial/controllers/tutorial_controller.dart';
import 'package:trovero/features/tutorial/models/training_records.dart';
import 'package:trovero/features/tutorial/models/tutorial_step.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_progress.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_notice.dart';

/// Painel no topo do tutorial: em que parte a pessoa está e o que fazer agora.
class TutorialGuide extends StatelessWidget {
  const TutorialGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final controller = context.watch<TutorialController>();
    final step = controller.step;
    final isDone = step == TutorialStep.done;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.background, width: 2)),
        // Duas cores com um corte inclinado, como uma faixa.
        gradient: LinearGradient(
          begin: const Alignment(-1, -.6),
          end: const Alignment(1, .6),
          stops: const [0, .72, .72, 1],
          colors: [
            colors.secondary,
            colors.secondary,
            colors.secondaryFacet,
            colors.secondaryFacet,
          ],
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
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.onSecondary,
                    ),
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
                  // Quem está digitando já leu, e o formulário precisa do espaço.
                  if (MediaQuery.viewInsetsOf(context).bottom == 0)
                    _message(
                      context,
                      step.messageIn(context.l10n, controller.name),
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

  Widget _message(BuildContext context, String message) {
    final style = Theme.of(
      context,
    ).textTheme.titleMedium!.copyWith(color: AppColors.of(context).onSecondary);
    return ConstrainedBox(
      // Três linhas, para o app embaixo não mudar de tamanho a cada passo.
      constraints: BoxConstraints(
        minHeight:
            MediaQuery.textScalerOf(context).scale(style.fontSize!) *
            style.height! *
            3,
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
          child: Text(message, key: ValueKey(message), style: style),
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
    await context.read<TrainingRecords>().keep();
    // Um segundo toque não pode fechar também a tela de trás.
    if (!route.isCurrent) return;
    navigator.pop();
    AppNotice.show(messenger, icon: LucideIcons.gem, message: message);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: context.l10n.tutorialKeep,
          onPressed: () => _keep(context),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.of(context).onSecondary,
            minimumSize: const Size.fromHeight(AppSizes.touchTarget),
          ),
          child: Text(context.l10n.tutorialDiscard),
        ),
      ],
    );
  }
}

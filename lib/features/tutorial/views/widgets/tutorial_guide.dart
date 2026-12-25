import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/categories/views/category_form_page.dart';
import 'package:trovero/features/tutorial/controllers/tutorial_controller.dart';
import 'package:trovero/features/tutorial/models/tutorial_step.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_progress.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/storage/local_storage.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';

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
                  if (isDone) const _FinishButton(),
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

/// Leva quem está começando ao formulário de verdade. Quem está revendo só sai.
class _FinishButton extends StatelessWidget {
  const _FinishButton();

  @override
  Widget build(BuildContext context) {
    // Os providers daqui são os do treino.
    final hasCategories = LocalStorage.instance.categories.isNotEmpty;

    return AppButton(
      label: hasCategories
          ? context.l10n.tutorialFinish
          : context.l10n.tutorialStart,
      onPressed: () => hasCategories
          ? Navigator.pop(context)
          : Navigator.pushReplacementNamed(context, CategoryFormPage.route),
    );
  }
}

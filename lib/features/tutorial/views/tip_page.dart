import 'package:flutter/material.dart';
import 'package:trovero/features/tutorial/models/app_tip.dart';
import 'package:trovero/features/tutorial/views/widgets/tip_example.dart';
import 'package:trovero/features/tutorial/views/widgets/tip_practice.dart';
import 'package:trovero/features/tutorial/views/widgets/tutorial_sandbox.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';
import 'package:trovero/shared/widgets/app_header.dart';

/// Um recurso do app: o passo a passo e um exemplo. Os gestos dão para treinar ali
/// mesmo, com itens que não são da conta.
class TipPage extends StatelessWidget {
  const TipPage({super.key, required this.tip});

  /// Recebe o [AppTip] em `arguments`.
  static const String route = '/how-to-use/tip';

  final AppTip tip;

  static const double _numberWidth = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + AppSizes.page,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.page,
            children: [
              AppBandHero.header(
                id: tip.name,
                child: AppHeader(
                  title: tip.titleIn(context.l10n),
                  subtitle: tip.summaryIn(context.l10n),
                  color: tip.color,
                ),
              ),
              Column(
                spacing: AppSizes.lg,
                children: [
                  for (final (index, step) in tip.stepsIn(context.l10n).indexed)
                    _step(context, index + 1, step),
                ],
              ),
              switch (tip) {
                AppTip.status ||
                AppTip.wanted => TutorialSandbox(child: TipPractice(tip: tip)),
                _ => TipExample(tip: tip),
              },
            ],
          ),
        ),
      ),
    );
  }

  Widget _step(BuildContext context, int number, String text) {
    final texts = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: AppSizes.lg,
          children: [
            SizedBox(
              // Igual em todos, para os textos começarem no mesmo lugar.
              width: MediaQuery.textScalerOf(context).scale(_numberWidth),
              child: Text('$number', style: texts.headlineMedium),
            ),
            Expanded(
              child: Text(
                text,
                style: texts.titleMedium!.copyWith(fontWeight: FontWeight.w400),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/category_color.dart';

/// Um recurso que o tutorial não mostra, explicado em Como usar o Trovero.
enum AppTip {
  status(LucideIcons.hand, CategoryColor.purple),
  wanted(LucideIcons.gem, CategoryColor.red),
  progress(LucideIcons.circlePlay, CategoryColor.orange),
  draw(LucideIcons.dices, CategoryColor.green),
  receive(LucideIcons.squareArrowDown, CategoryColor.blue),
  cards(LucideIcons.share2, CategoryColor.pink);

  const AppTip(this.icon, this.color);

  final IconData icon;
  final CategoryColor color;

  String titleIn(AppLocalizations l10n) => switch (this) {
    status => l10n.tipStatusTitle,
    wanted => l10n.wanted,
    progress => l10n.progress,
    draw => l10n.tipDrawTitle,
    receive => l10n.tipReceiveTitle,
    cards => l10n.tipCardsTitle,
  };

  /// Uma linha, para a lista.
  String summaryIn(AppLocalizations l10n) => switch (this) {
    status => l10n.tipStatusSummary,
    wanted => l10n.tipWantedSummary,
    progress => l10n.tipProgressSummary,
    draw => l10n.tipDrawSummary,
    receive => l10n.tipReceiveSummary,
    cards => l10n.tipCardsSummary,
  };

  /// O passo a passo. No arquivo de textos, cada linha é um passo.
  List<String> stepsIn(AppLocalizations l10n) => switch (this) {
    status => l10n.tipStatusSteps,
    wanted => l10n.tipWantedSteps,
    progress => l10n.tipProgressSteps,
    draw => l10n.tipDrawSteps,
    receive => l10n.tipReceiveSteps,
    cards => l10n.tipCardsSteps,
  }.split('\n');
}

import 'package:trovero/l10n/l10n.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Barra de baixo com as três áreas do app.
///
/// Pode ficar também em telas abertas por cima da `HomePage`: tocar em uma área
/// volta para ela.
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({super.key});

  static const BorderRadius _radius = BorderRadius.vertical(
    top: Radius.circular(30),
  );

  static (IconData, String) _describe(AppLocalizations l10n, HomeTab tab) =>
      switch (tab) {
        HomeTab.categories => (LucideIcons.layoutGrid, l10n.categories),
        HomeTab.collections => (LucideIcons.layers, l10n.collections),
        HomeTab.profile => (LucideIcons.userRound, l10n.profile),
      };

  void _open(BuildContext context, HomeTab tab) {
    context.read<HomeController>().select(tab);
    Navigator.popUntil(context, ModalRoute.withName(HomePage.route));
  }

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<HomeController>().tab;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Material(
      color: AppColors.of(context).surface,
      borderRadius: _radius,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSizes.md,
          0,
          AppSizes.md,
          math.max(AppSizes.md, bottomInset),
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
              child: Row(
                children: [
                  for (final tab in HomeTab.values)
                    Expanded(
                      child: _tab(context, tab, isSelected: tab == selected),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, HomeTab tab, {required bool isSelected}) {
    final colors = AppColors.of(context);
    final (icon, label) = _describe(context.l10n, tab);

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () => _open(context, tab),
        borderRadius: _radius,
        child: Padding(
          padding: const EdgeInsets.only(top: 13, bottom: AppSizes.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 62,
                height: 32,
                decoration: ShapeDecoration(
                  color: isSelected
                      ? colors.secondary
                      : colors.secondary.withValues(alpha: 0),
                  shape: const StadiumBorder(),
                ),
                child: Icon(
                  icon,
                  size: 23,
                  color: isSelected ? colors.onSecondary : colors.textSecondary,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? colors.primary : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

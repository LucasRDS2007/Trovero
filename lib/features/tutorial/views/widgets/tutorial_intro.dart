import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_facet_circle.dart';

/// Antes do treino, uma tela só para ler: para que serve o app e o que são categorias,
/// itens, status e coleções.
class TutorialIntro extends StatelessWidget {
  const TutorialIntro({super.key, required this.onStart});

  final VoidCallback onStart;

  static const double _iconSize = 48;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final texts = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.tutorialSkip),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.page,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSizes.md,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.introTitle,
                            style: texts.headlineMedium,
                          ),
                        ),
                        Text(
                          l10n.introSummary,
                          style: texts.bodyLarge!.copyWith(
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        _part(
                          context,
                          icon: LucideIcons.shapes,
                          color: CategoryColor.purple,
                          title: l10n.introCategories,
                          text: l10n.introCategoriesText,
                        ),
                        _part(
                          context,
                          icon: LucideIcons.clapperboard,
                          color: CategoryColor.orange,
                          title: l10n.introItems,
                          text: l10n.introItemsText,
                        ),
                        _part(
                          context,
                          icon: LucideIcons.gem,
                          color: CategoryColor.green,
                          title: l10n.introStatus,
                          text: l10n.introStatusText,
                          child: _statuses(context),
                        ),
                        _part(
                          context,
                          icon: LucideIcons.layers,
                          color: CategoryColor.blue,
                          title: l10n.introCollections,
                          text: l10n.introCollectionsText,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.page,
                    AppSizes.md,
                    AppSizes.page,
                    AppSizes.md,
                  ),
                  child: AppButton(label: l10n.introStart, onPressed: onStart),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _part(
    BuildContext context, {
    required IconData icon,
    required CategoryColor color,
    required String title,
    required String text,
    Widget? child,
  }) {
    final texts = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.lg,
        children: [
          AppFacetCircle(
            icon: icon,
            color: color.base,
            iconColor: color.ink,
            size: _iconSize,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: texts.titleLarge!.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                Text(text, style: texts.bodyMedium!.copyWith(height: 1.3)),
                ?child,
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// As três pedras, como nas listas.
  Widget _statuses(BuildContext context) {
    final color = AppColors.of(context).primary;
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.xs),
      child: Wrap(
        spacing: AppSizes.sm,
        runSpacing: AppSizes.xs,
        children: [
          for (final status in ItemStatus.defaults)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                ItemStatusIcon(status: status, color: color),
                Flexible(
                  child: Text(
                    status.nameIn(context.l10n, null),
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall!.copyWith(color: color),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

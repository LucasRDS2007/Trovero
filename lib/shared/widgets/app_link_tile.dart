import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Linha que abre outra tela ou uma escolha, com o valor atual opcional à direita.
class AppLinkTile extends StatelessWidget {
  const AppLinkTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.buttonHeight),
            child: Row(
              spacing: AppSizes.md,
              children: [
                Icon(icon, color: colors.textSecondary),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: AppSizes.md,
                    children: [
                      Flexible(child: Text(label, style: texts.titleMedium)),
                      if (value case final value?)
                        Flexible(
                          child: Text(
                            value,
                            style: texts.bodyMedium,
                            textAlign: TextAlign.end,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  LucideIcons.chevronRight,
                  size: 20,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Opção do [AppOptionsSheet].
class AppSheetOption<T> {
  const AppSheetOption({
    required this.value,
    required this.icon,
    required this.label,
    this.isSelected,
    this.isDestructive = false,
  });

  final T value;
  final IconData icon;
  final String label;

  /// Só para escolhas em que uma opção já está valendo.
  final bool? isSelected;
  final bool isDestructive;
}

/// Lista de opções que sobe da base da tela.
abstract final class AppOptionsSheet {
  /// Retorna o valor escolhido, ou `null` se a pessoa desistiu.
  static Future<T?> show<T>(
    BuildContext context, {
    required List<AppSheetOption<T>> options,
    String? title,
  }) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;

    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: colors.surface,
      barrierColor: colors.scrim,
      barrierLabel: context.l10n.close,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.page,
                    AppSizes.md,
                    AppSizes.page,
                    AppSizes.xs,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(title, style: texts.headlineSmall),
                  ),
                ),
              for (final option in options) _tile(context, option),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _tile<T>(BuildContext context, AppSheetOption<T> option) {
    final colors = AppColors.of(context);
    final color = option.isDestructive ? colors.error : colors.textPrimary;

    return Semantics(
      selected: option.isSelected,
      child: ListTile(
        leading: Icon(option.icon, color: color),
        title: Text(
          option.label,
          style: Theme.of(context).textTheme.labelLarge!.copyWith(color: color),
        ),
        trailing: option.isSelected ?? false
            ? Icon(LucideIcons.check, color: colors.primary)
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.page,
          vertical: 4,
        ),
        onTap: () => Navigator.pop(context, option.value),
      ),
    );
  }
}

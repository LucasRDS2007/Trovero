import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/firebase/usage_controller.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/shared/privacy_policy.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';

/// Pede, uma vez só, a permissão para registrar o uso e as falhas. As duas respostas
/// têm o mesmo destaque, e fechar vale como não.
class UsageConsentSheet extends StatelessWidget {
  const UsageConsentSheet._();

  static Future<void> showIfNeeded(BuildContext context) async {
    final controller = context.read<UsageController>();
    if (!controller.needsAnswer || !context.read<UsageLog>().isAvailable) {
      return;
    }
    final colors = AppColors.of(context);
    final isAllowed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: colors.surface,
      barrierColor: colors.scrim,
      barrierLabel: context.l10n.close,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (_) => const UsageConsentSheet._(),
    );
    await controller.setAllowed(isAllowed ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;

    Widget answer(String label, bool value) => AppButton(
      label: label,
      color: colors.background,
      onColor: colors.textPrimary,
      onPressed: () => Navigator.pop(context, value),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.md,
          children: [
            Semantics(
              header: true,
              child: Text(
                context.l10n.usageConsentTitle,
                style: texts.headlineSmall,
              ),
            ),
            Text(context.l10n.usageConsentMessage, style: texts.bodyMedium),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => PrivacyPolicy.open(context),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: Text(context.l10n.privacyPolicy),
              ),
            ),
            answer(context.l10n.usageAllow, true),
            answer(context.l10n.usageDeny, false),
          ],
        ),
      ),
    );
  }
}

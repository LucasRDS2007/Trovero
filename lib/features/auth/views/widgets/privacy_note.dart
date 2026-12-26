import 'package:flutter/material.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/privacy_policy.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Idade mínima e política de privacidade, onde uma conta pode ser criada. Tocar abre a
/// política.
class PrivacyNote extends StatelessWidget {
  const PrivacyNote({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => PrivacyPolicy.open(context),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.xs,
          vertical: AppSizes.sm,
        ),
        foregroundColor: AppColors.of(context).textSecondary,
        textStyle: Theme.of(context).textTheme.bodySmall,
      ),
      child: Text(context.l10n.privacyNote, textAlign: TextAlign.center),
    );
  }
}

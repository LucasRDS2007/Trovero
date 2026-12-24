import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';

/// Tela de formulário: título com fechar, prévia de largura total, campos e um
/// botão fixo embaixo, que sobe com o teclado.
class AppFormPage extends StatelessWidget {
  const AppFormPage({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    required this.child,
    this.preview,
  });

  final String title;
  final String submitLabel;
  final VoidCallback onSubmit;

  /// Os campos. Em telas largas, ficam no meio com largura limitada.
  final Widget child;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _title(context),
                    const SizedBox(height: 8),
                    ?preview,
                    _centered(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.xl,
                        AppSizes.md,
                        AppSizes.xl,
                        AppSizes.xl,
                      ),
                      child: child,
                    ),
                  ],
                ),
              ),
            ),
            _centered(
              padding: EdgeInsets.fromLTRB(
                AppSizes.xl,
                AppSizes.sm,
                AppSizes.xl,
                MediaQuery.paddingOf(context).bottom + AppSizes.md,
              ),
              child: AppButton(label: submitLabel, onPressed: onSubmit),
            ),
          ],
        ),
      ),
    );
  }

  Widget _centered({required EdgeInsets padding, required Widget child}) {
    return Container(
      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
      padding: padding,
      child: child,
    );
  }

  Widget _title(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(8, AppSizes.sm, AppSizes.xl, 0),
      child: Row(
        spacing: 4,
        children: [
          AppIconButton(
            icon: LucideIcons.x,
            tooltip: context.l10n.close,
            onPressed: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: AppFittedTitle(
              title,
              style: Theme.of(context).textTheme.headlineSmall!,
              minFontSize: 20,
            ),
          ),
        ],
      ),
    );
  }
}

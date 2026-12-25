import 'dart:async';

import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';

/// Pede confirmação antes de uma ação que não dá para desfazer.
///
/// ```dart
/// final confirmed = await AppConfirmDialog.show(
///   context,
///   title: 'Excluir Livros?',
///   message: 'Não dá para desfazer.',
///   confirmLabel: 'Excluir categoria',
/// );
/// ```
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog._({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.waitSeconds,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final int waitSeconds;

  /// Retorna `true` só se a pessoa confirmou. Com [waitSeconds], o botão de confirmar
  /// começa travado, para o que é grave demais para um toque por impulso.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    int waitSeconds = 0,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.of(context).scrim,
      barrierLabel: context.l10n.close,
      builder: (_) => AppConfirmDialog._(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        waitSeconds: waitSeconds,
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(26),
      constraints: const BoxConstraints(maxWidth: 338),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(36)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.page,
          30,
          AppSizes.page,
          AppSizes.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.sm,
          children: [
            AppFittedTitle(
              title,
              style: texts.headlineSmall!.copyWith(color: colors.textPrimary),
              textAlign: TextAlign.center,
              maxLines: 3,
              minFontSize: 20,
            ),
            Text(message, style: texts.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 2),
            _ConfirmButton(label: confirmLabel, waitSeconds: waitSeconds),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
                minimumSize: const Size.fromHeight(52),
                shape: const StadiumBorder(),
                textStyle: texts.labelLarge,
              ),
              child: Text(context.l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Conta os segundos e só então aceita o toque.
class _ConfirmButton extends StatefulWidget {
  const _ConfirmButton({required this.label, required this.waitSeconds});

  final String label;
  final int waitSeconds;

  @override
  State<_ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<_ConfirmButton> {
  late int _remaining = widget.waitSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_remaining > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), _tick);
    }
  }

  void _tick(Timer timer) {
    setState(() => _remaining--);
    if (_remaining == 0) timer.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWaiting = _remaining > 0;
    return AppButton(
      label: isWaiting ? context.l10n.confirmWait(_remaining) : widget.label,
      destructive: true,
      onPressed: isWaiting ? null : () => Navigator.pop(context, true),
    );
  }
}

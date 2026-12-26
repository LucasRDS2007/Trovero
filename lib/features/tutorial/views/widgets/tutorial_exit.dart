import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/tutorial/controllers/tutorial_controller.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/widgets/app_confirm_dialog.dart';

/// Sair do tutorial antes do fim. Se a pessoa já criou algo, confirma antes: um toque sem
/// querer perderia tudo.
class TutorialExit {
  const TutorialExit._();

  static Future<void> leave(BuildContext context) async {
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context)!;
    final tutorial = context.read<TutorialController>();
    final leaves =
        !tutorial.hasCreated ||
        await AppConfirmDialog.show(
          context,
          title: context.l10n.tutorialLeaveTitle,
          message: context.l10n.tutorialLeaveMessage,
          confirmLabel: context.l10n.tutorialLeave,
        );
    if (!leaves || !navigator.mounted || !route.isCurrent) return;
    tutorial.logLeft(keeps: false);
    navigator.pop();
  }
}

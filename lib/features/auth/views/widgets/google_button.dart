import 'package:flutter/widgets.dart';
import 'package:trovero/features/auth/controllers/auth_form_controller.dart';
import 'package:trovero/features/auth/views/auth_navigation.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/widgets/app_button.dart';

/// Entra com a conta Google do celular ou cria a conta do Trovero com ela.
class GoogleButton extends StatelessWidget {
  const GoogleButton(this.controller, {super.key});

  final AuthFormController controller;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: context.l10n.continueWithGoogle,
      outlined: true,
      onPressed: controller.isBusy
          ? null
          : () => AuthNavigation.signInWithGoogle(context, controller),
    );
  }
}

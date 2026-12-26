import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/controllers/sign_up_controller.dart';
import 'package:trovero/features/auth/models/auth_rules.dart';
import 'package:trovero/features/auth/views/auth_navigation.dart';
import 'package:trovero/features/auth/views/widgets/auth_form_layout.dart';
import 'package:trovero/features/auth/views/widgets/auth_submit_button.dart';
import 'package:trovero/features/auth/views/widgets/google_button.dart';
import 'package:trovero/features/auth/views/widgets/privacy_note.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Tela de criar conta.
class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  static const String route = '/sign-up';

  Future<void> _signUp(BuildContext context) {
    final controller = context.read<SignUpController>();
    return AuthNavigation.submit(
      context,
      controller,
      newPassword: controller.password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SignUpController>();

    return AuthFormLayout(
      controller: controller,
      title: context.l10n.signUp,
      subtitle: context.l10n.signUpTagline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: context.l10n.nameLabel,
            hint: context.l10n.personNameHint,
            controller: controller.name,
            validator: (value) => AuthRules.name(context.l10n, value),
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSizes.md),
          AppTextField(
            label: context.l10n.emailLabel,
            hint: context.l10n.emailHint,
            controller: controller.email,
            validator: (value) => AuthRules.email(context.l10n, value),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSizes.md),
          AppTextField(
            label: context.l10n.passwordLabel,
            hint: context.l10n.newPasswordHint(AuthRules.minPasswordLength),
            controller: controller.password,
            validator: (value) => AuthRules.newPassword(context.l10n, value),
            obscureText: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _signUp(context),
          ),
          const SizedBox(height: AppSizes.xxl),
          Text(
            context.l10n.signUpCloudNote,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSizes.xxl),
          AuthSubmitButton(
            controller: controller,
            label: context.l10n.signUp,
            busyLabel: context.l10n.signingUp,
            onPressed: () => _signUp(context),
          ),
          const SizedBox(height: AppSizes.sm),
          GoogleButton(controller),
          const SizedBox(height: AppSizes.sm),
          const PrivacyNote(),
        ],
      ),
    );
  }
}

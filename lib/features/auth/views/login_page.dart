import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/controllers/login_controller.dart';
import 'package:trovero/features/auth/models/auth_rules.dart';
import 'package:trovero/features/auth/views/recover_password_page.dart';
import 'package:trovero/features/auth/views/sign_up_page.dart';
import 'package:trovero/features/auth/views/widgets/auth_submit_button.dart';
import 'package:trovero/shared/widgets/app_coming_soon.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_logo.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Tela de entrar, a primeira do app.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static const String route = '/login';

  // Posição da pedra, que sangra pelo topo e pela direita da tela.
  static const double _logoSize = 440;
  static const double _logoLeft = 74;
  static const double _logoTop = -158;

  /// Onde o conteúdo começa, logo abaixo da ponta da pedra.
  static const double _contentTop = 260;

  Future<void> _signIn(BuildContext context) async {
    final hasEntered = await context.read<LoginController>().submit();
    if (!hasEntered || !context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, HomePage.route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          // O símbolo continua até o topo, por trás da hora.
          clipBehavior: Clip.none,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    left: _logoLeft,
                    top: _logoTop,
                    child: ExcludeSemantics(child: AppLogo(size: _logoSize)),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.page,
                      _contentTop,
                      AppSizes.page,
                      AppSizes.page + MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    child: _content(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final controller = context.watch<LoginController>();
    final texts = Theme.of(context).textTheme;

    return Form(
      key: controller.formKey,
      autovalidateMode: controller.autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Trovero', style: texts.displayLarge),
          ),
          const SizedBox(height: AppSizes.lg),
          Text(context.l10n.loginTagline, style: texts.titleLarge),
          const SizedBox(height: AppSizes.xl),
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
            hint: context.l10n.passwordHint,
            controller: controller.password,
            validator: (value) => AuthRules.password(context.l10n, value),
            obscureText: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _signIn(context),
          ),
          const SizedBox(height: AppSizes.xl),
          AuthSubmitButton(
            controller: controller,
            label: context.l10n.signIn,
            busyLabel: context.l10n.signingIn,
            onPressed: () => _signIn(context),
          ),
          const SizedBox(height: AppSizes.sm),
          AppButton(
            label: context.l10n.continueWithGoogle,
            outlined: true,
            onPressed: () => showComingSoon(context),
          ),
          const SizedBox(height: AppSizes.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              _link(
                context,
                label: context.l10n.signUp,
                strong: true,
                onPressed: () => Navigator.pushNamed(context, SignUpPage.route),
              ),
              _link(
                context,
                label: context.l10n.forgotPassword,
                onPressed: () => Navigator.pushNamed(
                  context,
                  RecoverPasswordPage.route,
                  arguments: controller.email.text.trim(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _link(
    BuildContext context, {
    required String label,
    required VoidCallback onPressed,
    bool strong = false,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
        textStyle: Theme.of(context).textTheme.labelMedium!.copyWith(
          fontWeight: strong ? FontWeight.w600 : null,
        ),
      ),
      child: Text(label),
    );
  }
}

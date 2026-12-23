import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/controllers/sign_up_controller.dart';
import 'package:trovero/features/auth/models/auth_rules.dart';
import 'package:trovero/features/auth/views/widgets/auth_submit_button.dart';
import 'package:trovero/shared/widgets/app_coming_soon.dart';
import 'package:trovero/features/home/views/home_page.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_header.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Tela de criar conta.
class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  static const String route = '/sign-up';

  Future<void> _signUp(BuildContext context) async {
    final hasEntered = await context.read<SignUpController>().submit();
    if (!hasEntered || !context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, HomePage.route, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const AppHeader(
                title: 'Criar conta',
                subtitle: 'Tudo o que você quer, num lugar só',
              ),
              Container(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                padding: EdgeInsets.fromLTRB(
                  AppSizes.page,
                  AppSizes.xxl,
                  AppSizes.page,
                  AppSizes.page + MediaQuery.viewPaddingOf(context).bottom,
                ),
                child: _form(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final controller = context.watch<SignUpController>();

    return Form(
      key: controller.formKey,
      autovalidateMode: controller.autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Nome',
            hint: 'Como quer ser chamado',
            controller: controller.name,
            validator: AuthRules.name,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSizes.md),
          AppTextField(
            label: 'E-mail',
            hint: 'voce@email.com',
            controller: controller.email,
            validator: AuthRules.email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSizes.md),
          AppTextField(
            label: 'Senha',
            hint: 'Pelo menos ${AuthRules.minPasswordLength} caracteres',
            controller: controller.password,
            validator: AuthRules.newPassword,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _signUp(context),
          ),
          const SizedBox(height: AppSizes.xxl),
          Text(
            'Seus interesses ficam salvos na nuvem e também abrem sem internet.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSizes.xxl),
          AuthSubmitButton(
            controller: controller,
            label: 'Criar conta',
            busyLabel: 'Criando conta...',
            onPressed: () => _signUp(context),
          ),
          const SizedBox(height: AppSizes.sm),
          AppButton(
            label: 'Continuar com Google',
            outlined: true,
            onPressed: () => showComingSoon(context),
          ),
        ],
      ),
    );
  }
}

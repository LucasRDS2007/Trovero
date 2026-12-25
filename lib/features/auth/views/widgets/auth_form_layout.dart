import 'package:flutter/material.dart';
import 'package:trovero/features/auth/controllers/auth_form_controller.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_header.dart';

/// Estrutura das telas da conta que têm cabeçalho: título em cima e os campos
/// embaixo.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    required this.controller,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final AuthFormController controller;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              AppHeader(title: title, subtitle: subtitle),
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
                child: Form(
                  key: controller.formKey,
                  autovalidateMode: controller.autovalidateMode,
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

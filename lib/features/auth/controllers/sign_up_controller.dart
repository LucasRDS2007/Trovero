import 'package:flutter/widgets.dart';
import 'package:trovero/features/auth/controllers/auth_form_controller.dart';

/// Estado e ações da tela de criar conta.
class SignUpController extends AuthFormController {
  SignUpController(super.repository, {required this.language});

  /// Idioma do e-mail com o código.
  final String language;

  final TextEditingController name = TextEditingController();

  @override
  Future<void> send() => repository.signUp(
    name: name.text.trim(),
    email: email.text.trim(),
    password: password.text,
    language: language,
  );

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }
}

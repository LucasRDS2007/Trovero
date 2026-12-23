import 'package:flutter/widgets.dart';
import 'package:trovero/features/auth/controllers/auth_form_controller.dart';

/// Estado e ações da tela de criar conta.
class SignUpController extends AuthFormController {
  SignUpController(super.repository);

  final TextEditingController name = TextEditingController();

  @override
  Future<void> send() => repository.signUp(
    name: name.text.trim(),
    email: email.text.trim(),
    password: password.text,
  );

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }
}

import 'package:trovero/features/auth/controllers/auth_form_controller.dart';

/// Estado e ações da tela de entrar.
class LoginController extends AuthFormController {
  LoginController(super.repository);

  @override
  Future<void> send() =>
      repository.signIn(email: email.text.trim(), password: password.text);
}

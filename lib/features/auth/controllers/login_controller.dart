import 'package:flutter/widgets.dart';

/// Estado e ações da tela de entrar.
class LoginController extends ChangeNotifier {
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();

  /// Entra no app. Retorna `true` se o acesso foi liberado.
  ///
  /// Provisório: até a etapa de conta e sincronização, sempre libera, sem
  /// conferir os campos.
  bool signIn() => true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }
}

import 'package:trovero/shared/utils.dart';

/// Regras dos dados de conta. Cada função devolve a mensagem de erro, ou
/// `null` se o valor for válido.
class AuthRules {
  const AuthRules._();

  static const int minPasswordLength = 8;

  static String? name(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Informe seu nome.';
    return null;
  }

  static String? email(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Informe seu e-mail.';
    if (!Utils.isEmail(email)) return 'Confira o e-mail digitado.';
    return null;
  }

  static String? password(String? value) {
    if ((value ?? '').isEmpty) return 'Informe sua senha.';
    return null;
  }

  static String? newPassword(String? value) {
    if ((value ?? '').length < minPasswordLength) {
      return 'Use pelo menos $minPasswordLength caracteres.';
    }
    return null;
  }
}

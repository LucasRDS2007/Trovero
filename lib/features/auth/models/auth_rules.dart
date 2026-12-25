import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/utils.dart';

/// Regras dos dados de conta. Cada função devolve a mensagem de erro, ou
/// `null` se o valor for válido.
class AuthRules {
  const AuthRules._();

  static const int minPasswordLength = 8;

  /// Quantos números o Supabase manda, conforme a configuração do projeto.
  static final RegExp _code = RegExp(r'^\d{6,10}$');

  static String? name(AppLocalizations l10n, String? value) {
    if ((value ?? '').trim().isEmpty) return l10n.personNameRequired;
    return null;
  }

  static String? email(AppLocalizations l10n, String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return l10n.emailRequired;
    if (!Utils.isEmail(email)) return l10n.emailInvalid;
    return null;
  }

  static String? password(AppLocalizations l10n, String? value) {
    if ((value ?? '').isEmpty) return l10n.passwordRequired;
    return null;
  }

  static String? code(AppLocalizations l10n, String? value) =>
      _code.hasMatch((value ?? '').trim()) ? null : l10n.recoverCodeInvalid;

  static String? newPassword(AppLocalizations l10n, String? value) {
    if ((value ?? '').length < minPasswordLength) {
      return l10n.passwordTooShort(minPasswordLength);
    }
    return null;
  }
}

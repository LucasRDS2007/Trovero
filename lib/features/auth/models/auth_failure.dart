import 'package:trovero/l10n/l10n.dart';

/// Por que não deu para entrar ou criar a conta.
enum AuthFailure implements Exception {
  invalidCredentials,
  emailInUse,
  weakPassword,
  samePassword,
  invalidCode,
  emailNotAccepted,
  emailDisabled,
  emailNotConfirmed,
  tooManyAttempts,
  offline,

  /// O servidor respondeu com erro, como ao não conseguir enviar um e-mail.
  serverError,

  /// A conta foi criada e espera a confirmação do e-mail.
  needsConfirmation,
  unknown;

  /// A partir do código de erro do Supabase.
  static AuthFailure fromCode(String? code) => switch (code) {
    'invalid_credentials' => invalidCredentials,
    'user_already_exists' || 'email_exists' => emailInUse,
    'weak_password' => weakPassword,
    'same_password' => samePassword,
    'otp_expired' => invalidCode,
    'email_address_invalid' ||
    'email_address_not_authorized' => emailNotAccepted,
    'email_provider_disabled' || 'signup_disabled' => emailDisabled,
    'email_not_confirmed' => emailNotConfirmed,
    'over_request_rate_limit' ||
    'over_email_send_rate_limit' => tooManyAttempts,
    _ => unknown,
  };

  /// Mensagem para a tela.
  String messageIn(AppLocalizations l10n) => switch (this) {
    invalidCredentials => l10n.authInvalidCredentials,
    emailInUse => l10n.authEmailInUse,
    weakPassword => l10n.authWeakPassword,
    samePassword => l10n.authSamePassword,
    invalidCode => l10n.authInvalidCode,
    emailNotAccepted => l10n.authEmailNotAccepted,
    emailDisabled => l10n.authEmailDisabled,
    emailNotConfirmed => l10n.authEmailNotConfirmed,
    tooManyAttempts => l10n.authTooManyAttempts,
    offline => l10n.authOffline,
    serverError => l10n.authServerError,
    needsConfirmation => l10n.authNeedsConfirmation,
    unknown => l10n.authUnknown,
  };
}

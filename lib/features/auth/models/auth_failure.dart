/// Falha ao entrar ou criar conta, com uma mensagem pronta para a tela.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  /// A partir do código de erro do Supabase.
  factory AuthFailure.fromCode(String? code) => AuthFailure(switch (code) {
    'invalid_credentials' => 'E-mail ou senha incorretos.',
    'user_already_exists' ||
    'email_exists' => 'Já existe uma conta com este e-mail.',
    'weak_password' => 'Esta senha é fácil de descobrir. Escolha outra.',
    'email_address_invalid' ||
    'email_address_not_authorized' => 'Não foi possível usar este e-mail.',
    'email_provider_disabled' ||
    'signup_disabled' => 'O acesso por e-mail está desligado no momento.',
    'email_not_confirmed' => 'Confirme seu e-mail antes de entrar.',
    'over_request_rate_limit' || 'over_email_send_rate_limit' =>
      'Muitas tentativas seguidas. Espere um pouco e tente de novo.',
    _ => 'Algo deu errado. Tente de novo.',
  });

  static const AuthFailure offline = AuthFailure(
    'Sem conexão. Confira sua internet e tente de novo.',
  );
  static const AuthFailure needsConfirmation = AuthFailure(
    'Enviamos um link para o seu e-mail. Confirme e depois entre.',
  );

  final String message;

  @override
  String toString() => 'AuthFailure: $message';
}

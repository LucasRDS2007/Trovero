/// Projeto do Trovero no Supabase, lido do arquivo `.env` ao compilar.
///
/// Os valores vão dentro do app e são públicos: quem protege os dados são as
/// regras do banco (`supabase/schema.sql`). Nunca coloque no `.env` uma chave secreta.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// ID do cliente "Web" no Google Cloud. Sem ele, só não dá para entrar com o Google.
  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );

  /// Avisa cedo, com o motivo, em vez de falhar ao entrar na conta.
  static void check() {
    if (url.isEmpty || publishableKey.isEmpty) {
      throw StateError(
        'Falta a configuração do Supabase. Crie o .env a partir do .env.example e '
        'rode com --dart-define-from-file=.env',
      );
    }
  }
}

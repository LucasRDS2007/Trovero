/// Projeto do Trovero no Supabase.
///
/// Os dois valores são públicos: quem protege os dados são as regras do banco
/// (`supabase/schema.sql`). Nunca coloque aqui uma chave secreta.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = 'https://heegnxilqumxitxuqtwl.supabase.co';
  static const String publishableKey =
      'sb_publishable_4omFAuOkwxizh7jsJRZzFg_-xvOo-oy';
}

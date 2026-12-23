import 'package:url_launcher/url_launcher.dart';

/// Endereço da internet de um item.
class ItemLink {
  const ItemLink._();

  /// O endereço completo, ou `null` se [text] não for um.
  static String? parse(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || trimmed.contains(RegExp(r'\s'))) return null;
    // Aceita "exemplo.com", como as pessoas escrevem.
    final uri = Uri.tryParse(
      trimmed.contains('://') ? trimmed : 'https://$trimmed',
    );
    final isWeb =
        uri != null && (uri.isScheme('https') || uri.isScheme('http'));
    return isWeb && uri.host.contains('.') ? uri.toString() : null;
  }

  /// O nome do site, como "youtube.com".
  static String siteOf(String link) =>
      Uri.parse(link).host.replaceFirst(RegExp(r'^(www|m)\.'), '');

  /// Abre no app do site ou no navegador. Retorna `false` se não deu.
  static Future<bool> open(String link) async {
    try {
      return await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}

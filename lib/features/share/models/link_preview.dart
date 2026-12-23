import 'dart:convert';

import 'package:trovero/features/items/models/item_link.dart';
import 'package:trovero/shared/utils.dart';

/// Título e imagem que uma página publica para quem mostra uma prévia dela, como
/// os apps de mensagem fazem.
class LinkPreview {
  const LinkPreview({this.title, this.imageUrl});

  /// Lê a página [html] aberta em [link].
  factory LinkPreview.parse(String html, {required String link}) {
    final tags = <String, String>{};
    for (final tag in _meta.allMatches(html)) {
      final attributes = {
        for (final match in _attribute.allMatches(tag[0]!))
          match[1]!.toLowerCase(): match[2] ?? match[3] ?? match[4]!,
      };
      final name = attributes['property'] ?? attributes['name'];
      final content = _decode(attributes['content'] ?? '');
      if (name != null && content.isNotEmpty) {
        tags.putIfAbsent(name.toLowerCase(), () => content);
      }
    }

    final title = _cleanTitle(
      tags['og:title'] ??
          tags['twitter:title'] ??
          _decode(_title.firstMatch(html)?[1] ?? ''),
      site: ItemLink.siteOf(link),
      siteName: tags['og:site_name'],
    );
    // Sem um título próprio, é uma página genérica, e a imagem é só um logo.
    if (title == null) return const LinkPreview();
    return LinkPreview(
      title: title,
      imageUrl: _imageUrl(tags['og:image'] ?? tags['twitter:image'], link),
    );
  }

  final String? title;
  final String? imageUrl;

  /// Se fala da mesma coisa que [name], o nome enviado pelo outro app: basta uma
  /// palavra em comum. Senão, pode ser uma página de busca, de login ou de erro.
  bool matches(String name) {
    Set<String> wordsOf(String text) => Utils.semAcentos(
      text,
    ).split(RegExp('[^a-z0-9]+')).where((word) => word.length > 2).toSet();
    final words = wordsOf(name);
    return words.isEmpty || words.any(wordsOf(title ?? '').contains);
  }

  static final RegExp _meta = RegExp(
    '<meta\\b(?:"[^"]*"|\'[^\']*\'|[^\'">])*>',
    caseSensitive: false,
  );
  static final RegExp _attribute = RegExp(
    '([\\w:-]+)\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\'|([^\\s"\'>]+))',
  );
  static final RegExp _title = RegExp(
    '<title[^>]*>([^<]*)</title>',
    caseSensitive: false,
  );

  /// O que alguns sites põem em volta do nome.
  static final Map<String, List<RegExp>> _wrappers = {
    'spotify': [
      RegExp(r'^(?:Ouça|Listen to) (.+)$'),
      RegExp(r'^(.+) [–-] (?:Álbum|Album|Single|EP|song|música) .+$'),
    ],
    'netflix': [RegExp(r'^(?:Confira|Assista a|Assista|Watch) (.+)$')],
    'steampowered': [
      RegExp(r'^(?:Economize|Save) \d+% (?:em|on) (.+)$'),
      RegExp(r'^(.+) (?:no|on) Steam$'),
    ],
    // Nome do lugar · endereço.
    'google': [RegExp(r'^(.+?) · .+$')],
  };

  static String? _cleanTitle(
    String raw, {
    required String site,
    required String? siteName,
  }) {
    var title = _oneLine(raw);
    final siteNames = {
      // A maior parte do endereço: de open.spotify.com, spotify.
      _plain(site.split('.').reduce((a, b) => b.length > a.length ? b : a)),
      if (siteName != null && siteName.isNotEmpty) _plain(siteName),
    };

    // "Bolo de cenoura - TudoGostoso": tira o fim, se for o nome do site.
    final cut = title.lastIndexOf(RegExp(r'\s[|–—•·-]\s'));
    if (cut > 0 && siteNames.any(_plain(title.substring(cut)).contains)) {
      title = title.substring(0, cut).trim();
    }
    for (final MapEntry(key: name, value: patterns) in _wrappers.entries) {
      if (!site.contains(name)) continue;
      for (final pattern in patterns) {
        title = pattern.firstMatch(title)?[1] ?? title;
      }
    }
    final isGeneric =
        siteNames.contains(_plain(title)) ||
        // "Google Search", "Google Maps": a página da busca, não o lugar.
        site.contains('google') && _plain(title).contains('google');
    return title.isEmpty || isGeneric ? null : title;
  }

  /// Só endereços seguros. Alguns sites mandam o caminho pela metade.
  static String? _imageUrl(String? address, String link) {
    if (address == null) return null;
    final uri = Uri.tryParse(address);
    if (uri == null) return null;
    final full = Uri.parse(link).resolveUri(uri);
    return full.host.isEmpty ? null : full.replace(scheme: 'https').toString();
  }

  /// Para comparar nomes: sem acentos, maiúsculas, espaços nem sinais.
  static String _plain(String text) =>
      Utils.semAcentos(text).toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

  static String _oneLine(String text) => text
      .replaceAll(RegExp(r'[\u200e\u200f]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static const Map<String, String> _entities = {
    'amp': '&',
    'quot': '"',
    'apos': "'",
    'lt': '<',
    'gt': '>',
    'nbsp': ' ',
    'ndash': '–',
    'mdash': '—',
    'bull': '•',
    'middot': '·',
    'lrm': '',
  };

  /// Troca códigos como `&amp;` e `&#39;` pelas letras.
  static String _decode(String text) => text.replaceAllMapped(
    RegExp(r'&(?:#x([0-9a-f]{1,6})|#(\d{1,7})|(\w+));', caseSensitive: false),
    (match) {
      final code = match[1] != null
          ? int.parse(match[1]!, radix: 16)
          : int.tryParse(match[2] ?? '');
      if (code != null) {
        return code <= 0x10FFFF ? String.fromCharCode(code) : '';
      }
      return _entities[match[3]!.toLowerCase()] ?? match[0]!;
    },
  );

  /// O texto da página, em UTF-8 ou no formato antigo que alguns sites usam.
  static String textOf(List<int> bytes) {
    final start = latin1.decode(bytes.take(2048).toList());
    final isOld = RegExp(
      'charset=["\']?(iso-8859-1|windows-1252)',
      caseSensitive: false,
    ).hasMatch(start);
    return isOld
        ? latin1.decode(bytes)
        : utf8.decode(bytes, allowMalformed: true);
  }
}

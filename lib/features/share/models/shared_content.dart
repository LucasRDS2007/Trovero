import 'package:trovero/features/items/models/item_link.dart';

/// O que outro app compartilhou, separado nos campos de um item.
class SharedContent {
  const SharedContent({this.name, this.link, this.description});

  /// Cada app manda de um jeito: só o link, o link com um título à parte ou tudo
  /// no mesmo [text].
  factory SharedContent.parse({required String text, String? title}) {
    final address = _address.firstMatch(text)?[0];
    final link = address == null ? null : ItemLink.parse(address);
    final rest = (link == null ? text : text.replaceFirst(address!, ' '))
        .trim();
    final cleanTitle = _cleanTitle(title ?? '');

    if (cleanTitle.isNotEmpty) {
      final isRepeated = rest.isEmpty || _cleanTitle(rest) == cleanTitle;
      return SharedContent(
        name: cleanTitle,
        link: link,
        description: isRepeated ? null : rest,
      );
    }
    // O Google Maps manda o nome na primeira linha e o endereço nas outras.
    final [first, ...others] = rest.split('\n');
    if (others.isNotEmpty && first.length <= _maxNameLength) {
      return SharedContent(
        name: _cleanTitle(first),
        link: link,
        description: others.join('\n').trim(),
      );
    }
    final isName = rest.length <= _maxNameLength;
    return SharedContent(
      name: isName && rest.isNotEmpty ? _cleanTitle(rest) : null,
      link: link,
      description: isName ? null : rest,
    );
  }

  final String? name;
  final String? link;
  final String? description;

  static const int _maxNameLength = 80;
  static final RegExp _address = RegExp(r'https?://\S+', caseSensitive: false);

  /// O YouTube manda algo como: Assista a "Nome do vídeo" no YouTube.
  static final RegExp _youTube = RegExp(
    r'^\S.*?["“](.+)["”].*YouTube\W*$',
    dotAll: true,
  );

  static String _cleanTitle(String title) {
    final line = title.replaceAll(RegExp(r'\s+'), ' ').trim();
    return _youTube.firstMatch(line)?[1] ?? line;
  }
}

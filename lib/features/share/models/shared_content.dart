import 'dart:io';

import 'package:trovero/features/items/models/item_link.dart';

/// O que outro app compartilhou, separado nos campos de um item.
class SharedContent {
  const SharedContent({this.name, this.link, this.description, this.image});

  /// Cada app manda de um jeito: só o link, o link com um título à parte ou tudo
  /// no mesmo [text].
  factory SharedContent.parse({String text = '', String? title, File? image}) {
    // Junto de uma imagem, o título e o texto podem ser só o nome do arquivo.
    if (image != null) {
      if (_fileName.hasMatch(text.trim())) text = '';
      if (text.trim().isEmpty) return SharedContent(image: image);
      if (_fileName.hasMatch((title ?? '').trim())) title = null;
    }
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
        image: image,
      );
    }
    // O Google Maps manda o nome na primeira linha e o endereço nas outras.
    final [first, ...others] = rest.split('\n');
    if (others.isNotEmpty && first.length <= _maxNameLength) {
      return SharedContent(
        name: _cleanTitle(first),
        link: link,
        description: others.join('\n').trim(),
        image: image,
      );
    }
    final isName = rest.length <= _maxNameLength;
    return SharedContent(
      name: isName && rest.isNotEmpty ? _cleanTitle(rest) : null,
      link: link,
      description: isName ? null : rest,
      image: image,
    );
  }

  final String? name;
  final String? link;
  final String? description;

  /// Arquivo temporário, que o formulário apaga ao fechar.
  final File? image;

  static const int _maxNameLength = 80;
  static final RegExp _fileName = RegExp(
    r'^(?!https?:)[^\n]*\.(jpe?g|png|webp|gif|heic)$',
    caseSensitive: false,
  );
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

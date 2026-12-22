import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Ícones que uma categoria pode ter.
enum CategoryIcon {
  book('Livro', LucideIcons.bookOpen),
  movie('Filme', LucideIcons.clapperboard),
  tv('Série', LucideIcons.tv),
  music('Música', LucideIcons.music),
  game('Jogo', LucideIcons.gamepad2),
  restaurant('Restaurante', LucideIcons.utensils),
  coffee('Café', LucideIcons.coffee),
  travel('Viagem', LucideIcons.plane),
  photo('Foto', LucideIcons.camera),
  course('Curso', LucideIcons.graduationCap),
  workout('Treino', LucideIcons.dumbbell),
  shopping('Compras', LucideIcons.shoppingBag);

  const CategoryIcon(this.label, this.data);

  /// Ícone salvo com o nome [key]. Se não existir mais, usa o primeiro.
  static CategoryIcon fromKey(String? key) =>
      values.firstWhere((icon) => icon.key == key, orElse: () => book);

  final String label;
  final IconData data;

  /// Nome salvo nos dados.
  String get key => name;
}

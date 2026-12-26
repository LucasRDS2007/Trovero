import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/l10n/l10n.dart';

/// Ícones que uma categoria pode ter.
enum CategoryIcon {
  book(LucideIcons.bookOpen),
  movie(LucideIcons.clapperboard),
  popcorn(LucideIcons.popcorn),
  tv(LucideIcons.tv),
  theater(LucideIcons.drama),
  music(LucideIcons.music),
  ticket(LucideIcons.ticket),
  game(LucideIcons.gamepad2),
  restaurant(LucideIcons.utensils),
  coffee(LucideIcons.coffee),
  travel(LucideIcons.plane),
  course(LucideIcons.graduationCap),

  // Fora da escolha, mas ainda usados por categorias antigas.
  photo(LucideIcons.camera),
  workout(LucideIcons.dumbbell),
  shopping(LucideIcons.shoppingBag);

  const CategoryIcon(this.data);

  /// Ícone salvo com o nome [key]. Se não existir mais, usa o primeiro.
  static CategoryIcon fromKey(String? key) =>
      values.firstWhere((icon) => icon.key == key, orElse: () => book);

  static const _retired = {photo, workout, shopping};

  /// Ícones para escolher. Um que saiu da lista só aparece para a categoria que
  /// já o usa, em [current].
  static List<CategoryIcon> choicesFor(CategoryIcon current) => [
    for (final icon in values)
      if (!_retired.contains(icon) || icon == current) icon,
  ];

  final IconData data;

  /// Nome salvo nos dados.
  String get key => name;

  String labelIn(AppLocalizations l10n) => switch (this) {
    book => l10n.iconBook,
    movie => l10n.iconMovie,
    popcorn => l10n.iconPopcorn,
    tv => l10n.iconTv,
    theater => l10n.iconTheater,
    music => l10n.iconMusic,
    ticket => l10n.iconTicket,
    game => l10n.iconGame,
    restaurant => l10n.iconRestaurant,
    coffee => l10n.iconCoffee,
    travel => l10n.iconTravel,
    photo => l10n.iconPhoto,
    course => l10n.iconCourse,
    workout => l10n.iconWorkout,
    shopping => l10n.iconShopping,
  };
}

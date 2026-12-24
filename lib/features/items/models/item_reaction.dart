import 'package:trovero/l10n/l10n.dart';

/// O que a pessoa achou de um item concluído, da pedra bruta à joia.
enum ItemReaction {
  hated,
  disliked,
  ok,
  liked,
  loved;

  /// Valor salvo nos dados, de 1 a 5.
  int get rating => index + 1;

  static ItemReaction? fromRating(int? rating) =>
      rating == null || rating < 1 || rating > values.length
      ? null
      : values[rating - 1];

  String labelIn(AppLocalizations l10n) => switch (this) {
    hated => l10n.reactionHated,
    disliked => l10n.reactionDisliked,
    ok => l10n.reactionOk,
    liked => l10n.reactionLiked,
    loved => l10n.reactionLoved,
  };
}

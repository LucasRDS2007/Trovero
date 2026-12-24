/// O que a pessoa achou de um item concluído, da pedra bruta à joia.
enum ItemReaction {
  hated('Detestei'),
  disliked('Não curti'),
  ok('Ok'),
  liked('Gostei'),
  loved('Joia rara');

  const ItemReaction(this.label);

  final String label;

  /// Valor salvo nos dados, de 1 a 5.
  int get rating => index + 1;

  static ItemReaction? fromRating(int? rating) =>
      rating == null || rating < 1 || rating > values.length
      ? null
      : values[rating - 1];
}

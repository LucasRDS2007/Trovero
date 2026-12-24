/// Como foi um item concluído. Tudo é opcional.
class ItemReview {
  const ItemReview({this.rating, this.comment, this.doneOn});

  factory ItemReview.fromMap(Map<dynamic, dynamic> map) {
    final doneOn = map['doneOn'] as String?;
    return ItemReview(
      rating: map['rating'] as int?,
      comment: map['comment'] as String?,
      doneOn: doneOn == null ? null : DateTime.parse(doneOn),
    );
  }

  static DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Valor de uma `ItemReaction`, de 1 a 5.
  final int? rating;

  /// O que a pessoa achou.
  final String? comment;

  /// Dia em que foi concluído, sem hora.
  final DateTime? doneOn;

  ItemReview withDoneOn(DateTime? doneOn) =>
      ItemReview(rating: rating, comment: comment, doneOn: doneOn);

  Map<String, dynamic> toMap() => {
    'rating': rating,
    'comment': comment,
    // Só o dia, para não mudar com o fuso horário.
    'doneOn': doneOn?.toIso8601String().substring(0, 10),
  };
}

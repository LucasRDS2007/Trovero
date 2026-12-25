import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_reaction.dart';
import 'package:trovero/features/items/models/item_status.dart';

/// O que a pessoa guardou e concluiu, separado por ano.
class Journal {
  Journal(this._items, {DateTime? today})
    : currentYear = (today ?? DateTime.now()).year;

  final List<Item> _items;
  final int currentYear;

  /// Tudo o que está concluído, de qualquer ano.
  late final List<Item> done = [
    for (final item in _items)
      if (item.status == ItemStatus.done) item,
  ];

  /// Concluídos sem o dia, que não entram em nenhum ano.
  late final List<Item> undated = [
    for (final item in done)
      if (item.review?.doneOn == null) item,
  ];

  /// Quantos a pessoa está curtindo hoje.
  late final int enjoyingCount = _items
      .where((item) => item.status == ItemStatus.enjoying)
      .length;

  late final JournalYear current = of(currentYear);

  /// Anos com algo guardado ou concluído, e o atual, em ordem.
  late final List<int> years = {
    currentYear,
    for (final item in _items) _createdYear(item),
    for (final item in done) ?item.review?.doneOn?.year,
  }.toList()..sort();

  JournalYear of(int year) => JournalYear._(
    year: year,
    createdCount: _items.where((item) => _createdYear(item) == year).length,
    done: [
      for (final item in done)
        if (item.review?.doneOn?.year == year) item,
    ]..sort(_latestFirst),
  );

  /// No mesmo dia, primeiro o que foi criado por último.
  static int _latestFirst(Item a, Item b) {
    final byDay = b.review!.doneOn!.compareTo(a.review!.doneOn!);
    return byDay != 0 ? byDay : b.sync.createdAt.compareTo(a.sync.createdAt);
  }

  static int _createdYear(Item item) => item.sync.createdAt.toLocal().year;
}

/// Um ano do [Journal].
class JournalYear {
  JournalYear._({
    required this.year,
    required this.createdCount,
    required this.done,
  });

  final int year;
  final int createdCount;

  /// Concluídos no ano, do último para o primeiro.
  final List<Item> done;

  /// Um grupo por mês, do último para o primeiro.
  late final List<({DateTime month, List<Item> items})> months = [
    for (final MapEntry(:key, :value) in _group(
      (item) => item.review!.doneOn!.month,
    ).entries)
      (month: DateTime(year, key), items: value),
  ];

  /// Quantos por categoria, da que tem mais para a que tem menos. O id é `null`
  /// nos itens sem categoria.
  late final List<({String? categoryId, int count})> categories = [
    for (final MapEntry(:key, :value) in _group(
      (item) => item.categoryId,
    ).entries)
      (categoryId: key, count: value.length),
  ]..sort((a, b) => b.count.compareTo(a.count));

  late final List<Item> withReaction = [
    for (final item in done)
      if (item.reaction != null) item,
  ];

  /// Concluídos com foto, na ordem em que aparecem para o cartão: dos preferidos aos
  /// que a pessoa não curtiu.
  late final List<Item> withPhoto = [
    for (final reaction in const [
      ItemReaction.loved,
      ItemReaction.liked,
      null,
      ItemReaction.ok,
      ItemReaction.disliked,
      ItemReaction.hated,
    ])
      for (final item in done)
        if (item.reaction == reaction && item.photo != null) item,
  ];

  int countOf(ItemReaction reaction) =>
      withReaction.where((item) => item.reaction == reaction).length;

  Map<K, List<Item>> _group<K>(K Function(Item item) keyOf) {
    final groups = <K, List<Item>>{};
    for (final item in done) {
      groups.putIfAbsent(keyOf(item), () => []).add(item);
    }
    return groups;
  }
}

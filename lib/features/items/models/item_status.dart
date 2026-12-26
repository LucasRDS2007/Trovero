import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/l10n/l10n.dart';

/// Status de acompanhamento de um item.
///
/// O item guarda só o [id]. Uma categoria pode dar outros nomes aos três (ver
/// [nameIn]) sem alterar os itens já salvos.
class ItemStatus implements UsageOption {
  const ItemStatus._(this.id);

  static const ItemStatus onList = ItemStatus._('onList');
  static const ItemStatus enjoying = ItemStatus._('enjoying');
  static const ItemStatus done = ItemStatus._('done');

  static const List<ItemStatus> defaults = [onList, enjoying, done];

  /// Status salvo com este [id]. Se não existir mais, usa Na lista.
  static ItemStatus fromId(String id) =>
      defaults.firstWhere((status) => status.id == id, orElse: () => onList);

  @override
  final String id;

  /// Nome padrão, usado também em itens sem categoria.
  String defaultNameIn(AppLocalizations l10n) => switch (this) {
    enjoying => l10n.statusEnjoying,
    done => l10n.statusDone,
    _ => l10n.statusOnList,
  };

  /// O nome que a pessoa deu, entre os [names] da categoria (ver
  /// `Category.statusNames`), ou `null` se vale o padrão.
  String? customNameIn(List<String>? names) {
    final name = names?[defaults.indexOf(this)] ?? '';
    return name.isEmpty ? null : name;
  }

  /// Nome a mostrar com os [names] da categoria.
  String nameIn(AppLocalizations l10n, List<String>? names) =>
      customNameIn(names) ?? defaultNameIn(l10n);
}

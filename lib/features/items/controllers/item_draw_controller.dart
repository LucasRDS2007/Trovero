import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';

/// Sorteia um dos itens que estão na lista, todos com a mesma chance e sem repetir
/// até passar por todos.
class ItemDrawController extends ChangeNotifier {
  /// [items] pode ter de tudo: só entram os que estão na lista.
  ItemDrawController(
    List<Item> items, {
    Random? random,
    this._usage = const NoUsageLog(),
  }) : _pool = _candidatesIn(items).toList(),
       _random = random ?? Random() {
    draw();
  }

  /// Com um só, não há o que sortear.
  static bool canDraw(List<Item> items) => _candidatesIn(items).length > 1;

  static Iterable<Item> _candidatesIn(List<Item> items) =>
      items.where((item) => item.status == ItemStatus.onList);

  final List<Item> _pool;
  final Random _random;
  final UsageLog _usage;

  /// Os que ainda não saíram nesta rodada.
  final List<Item> _bag = [];

  /// Quantos passam antes de parar. A primeira vez é a mais demorada.
  static const int _firstSpin = 16;
  static const int _nextSpins = 9;

  late Item winner;

  /// Quantos sobram antes do começo e depois do sorteado, para encher a tela.
  static const int margin = 4;

  /// Itens que passam pela tela, em ordem: a volta vai de [margin] a [winnerIndex].
  List<Item> get reel => _reel;
  List<Item> _reel = const [];

  int get winnerIndex => _reel.length - 1 - margin;
  bool get isFirst => _isFirst;
  bool _isFirst = true;

  /// A roleta quase para no anterior e escorrega para o sorteado. Nem sempre, para
  /// continuar sendo surpresa.
  bool get hasNearMiss => _hasNearMiss;
  bool _hasNearMiss = true;

  void draw() {
    final previous = _reel.isEmpty ? null : winner;
    if (_bag.isEmpty) {
      _bag.addAll([..._pool]..shuffle(_random));
      // O último de uma rodada não abre a seguinte.
      if (_bag.last == previous) _bag.insert(0, _bag.removeLast());
    }
    winner = _bag.removeLast();
    _isFirst = previous == null;
    _usage.log(UsageEvent.drawStarted, {
      'again': !_isFirst,
      'item_count': UsageLog.rangeOf(_pool.length),
    });
    _hasNearMiss = _isFirst || _random.nextBool();

    // Do sorteado para trás, sem dois iguais seguidos.
    final passing = [winner];
    final count = _isFirst ? _firstSpin : _nextSpins;
    while (passing.length < count) {
      passing.insert(0, _otherThan(passing.first));
    }
    // Sai do que estava na tela.
    if (previous != null && passing.first != previous) {
      passing.insert(0, previous);
    }
    for (var i = 0; i < margin; i++) {
      passing
        ..insert(0, _otherThan(passing.first))
        ..add(_otherThan(passing.last));
    }
    _reel = passing;
    notifyListeners();
  }

  Item _otherThan(Item item) {
    final others = _pool.where((other) => other != item).toList();
    return others[_random.nextInt(others.length)];
  }
}

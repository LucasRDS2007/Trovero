import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/item_page.dart';

/// Toques em um item das listas: um abre; dois marcam ou desmarcam Quero muito.
///
/// Só itens Na lista esperam pelo segundo toque. Os outros abrem na hora.
abstract final class ItemTaps {
  /// Curta, para a abertura não parecer lenta.
  static const Duration doubleTapWindow = Duration(milliseconds: 220);

  static Timer? _opening;
  static String? _openingId;

  static void tap(BuildContext context, Item item) {
    final isSecondTap = _openingId == item.id;
    _forget();
    if (isSecondTap) return _toggle(context, item);
    if (item.status != ItemStatus.onList ||
        MediaQuery.accessibleNavigationOf(context)) {
      return _open(context, item);
    }
    _openingId = item.id;
    _opening = Timer(doubleTapWindow, () {
      _forget();
      // A pessoa pode ter saído da lista nesse meio-tempo.
      if (!context.mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) {
        return;
      }
      _open(context, item);
    });
  }

  static void _forget() {
    _opening?.cancel();
    _opening = null;
    _openingId = null;
  }

  static void _open(BuildContext context, Item item) =>
      Navigator.pushNamed(context, ItemPage.route, arguments: item);

  static void _toggle(BuildContext context, Item item) {
    HapticFeedback.mediumImpact();
    context.read<ItemsController>().toggleWantedFromList(item);
  }
}

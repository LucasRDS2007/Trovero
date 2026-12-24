import 'package:flutter/material.dart';
import 'package:trovero/l10n/l10n.dart';

/// Avisa que a função ainda não existe. Provisório, enquanto o app é construído.
void showComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(context.l10n.comingSoon)));
}

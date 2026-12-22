import 'package:flutter/material.dart';

/// Avisa que a função ainda não existe. Provisório, enquanto o app é construído.
void showComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('Disponível em breve.')));
}

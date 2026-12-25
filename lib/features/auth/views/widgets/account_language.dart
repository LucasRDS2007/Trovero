import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';

/// Em volta do app de quem está na conta: guarda nela o idioma em uso, para os
/// e-mails chegarem no mesmo idioma.
class AccountLanguage extends StatefulWidget {
  const AccountLanguage({super.key, required this.child});

  final Widget child;

  @override
  State<AccountLanguage> createState() => _AccountLanguageState();
}

class _AccountLanguageState extends State<AccountLanguage> {
  /// Roda ao entrar e de novo sempre que o idioma muda.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    unawaited(context.read<AuthRepository>().saveLanguage(language));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

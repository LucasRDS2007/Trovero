import 'package:flutter/widgets.dart';
import 'package:trovero/l10n/generated/app_localizations.dart';

export 'package:trovero/l10n/generated/app_localizations.dart';

/// Os textos do app no idioma em uso: `context.l10n.save`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

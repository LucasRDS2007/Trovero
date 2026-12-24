import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/widgets/app_notice.dart';

/// Avisa que a função ainda não existe. Provisório, enquanto o app é construído.
void showComingSoon(BuildContext context) {
  AppNotice.show(
    ScaffoldMessenger.of(context),
    icon: LucideIcons.hourglass,
    message: context.l10n.comingSoon,
  );
}

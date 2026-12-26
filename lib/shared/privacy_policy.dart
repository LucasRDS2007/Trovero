import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/widgets/app_notice.dart';
import 'package:url_launcher/url_launcher.dart';

/// A política de privacidade, publicada no site (pasta `site`).
abstract final class PrivacyPolicy {
  static const String url = 'https://trovero-518819.web.app/privacidade.html';

  static Future<void> open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = context.l10n.openLinkFailed;
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // Sem navegador no celular.
    }
    if (opened) return;
    AppNotice.show(messenger, icon: LucideIcons.unlink, message: failure);
  }
}

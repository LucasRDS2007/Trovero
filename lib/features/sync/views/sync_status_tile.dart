import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Diz se está tudo salvo na nuvem. Com algo esperando, tocar tenta de novo.
class SyncStatusTile extends StatelessWidget {
  const SyncStatusTile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SyncController>();
    final texts = Theme.of(context).textTheme;
    final pending = controller.pendingCount;

    final (icon, text) = switch (controller.status) {
      SyncStatus.syncing => (LucideIcons.cloudUpload, context.l10n.syncing),
      SyncStatus.synced when pending == 0 => (
        LucideIcons.cloudCheck,
        context.l10n.allSynced,
      ),
      _ => (
        LucideIcons.cloudOff,
        pending == 0
            ? context.l10n.cloudOffline
            : context.l10n.pendingChanges(pending),
      ),
    };

    return Row(
      spacing: AppSizes.md,
      children: [
        Icon(icon, color: texts.bodyMedium!.color),
        Expanded(child: Text(text, style: texts.bodyMedium)),
        if (controller.status == SyncStatus.waiting)
          TextButton(
            onPressed: controller.sync,
            child: Text(context.l10n.syncRetry),
          ),
      ],
    );
  }
}

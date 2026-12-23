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
      SyncStatus.syncing => (LucideIcons.cloudUpload, 'Sincronizando...'),
      SyncStatus.synced when pending == 0 => (
        LucideIcons.cloudCheck,
        'Tudo salvo na nuvem',
      ),
      _ => (LucideIcons.cloudOff, _waitingText(pending)),
    };

    return Row(
      spacing: AppSizes.md,
      children: [
        Icon(icon, color: texts.bodyMedium!.color),
        Expanded(child: Text(text, style: texts.bodyMedium)),
        if (controller.status == SyncStatus.waiting)
          TextButton(
            onPressed: controller.sync,
            child: const Text('Tentar agora'),
          ),
      ],
    );
  }

  static String _waitingText(int pending) => switch (pending) {
    0 => 'Sem conexão com a nuvem',
    1 => '1 alteração ainda não foi para a nuvem',
    _ => '$pending alterações ainda não foram para a nuvem',
  };
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/shared/widgets/app_invite_band.dart';
import 'package:trovero/shared/widgets/app_loading_bands.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';

/// O que uma área mostra enquanto os dados da conta chegam a este aparelho pela
/// primeira vez. Sem isso, pareceria que a pessoa não tem nada.
class FirstLoadView extends StatelessWidget {
  const FirstLoadView({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SyncController>();

    return SingleChildScrollView(
      child: Column(
        children: [
          AppPageTitle(title: title),
          if (controller.status == SyncStatus.waiting)
            AppInviteBand(
              title: 'Não deu para buscar suas coisas',
              message: 'Confira sua internet e toque para tentar de novo.',
              icon: LucideIcons.refreshCw,
              closed: true,
              onTap: controller.sync,
            )
          else
            const AppLoadingBands(),
        ],
      ),
    );
  }
}

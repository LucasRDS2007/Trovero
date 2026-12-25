import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/share/controllers/share_card_controller.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';

/// Conta que dá para trocar a foto do cartão, e troca também pelas setas.
class ShareCardPhotoPicker extends StatelessWidget {
  const ShareCardPhotoPicker({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ShareCardController>();
    final index = controller.photoIndex;

    return Row(
      children: [
        _arrow(
          LucideIcons.chevronLeft,
          context.l10n.previousPhoto,
          isVisible: index > 0,
          onPressed: () => controller.selectPhoto(index - 1),
        ),
        Expanded(
          child: Text(
            context.l10n.shareSwipePhoto(index + 1, count),
            style: Theme.of(context).textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
        ),
        _arrow(
          LucideIcons.chevronRight,
          context.l10n.nextPhoto,
          isVisible: index < count - 1,
          onPressed: () => controller.selectPhoto(index + 1),
        ),
      ],
    );
  }

  Widget _arrow(
    IconData icon,
    String tooltip, {
    required bool isVisible,
    required VoidCallback onPressed,
  }) => Visibility(
    visible: isVisible,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: AppIconButton(icon: icon, tooltip: tooltip, onPressed: onPressed),
  );
}

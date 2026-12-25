import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/journal/controllers/journal_controller.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';

/// O ano aberto, com setas para os outros.
class JournalYearPicker extends StatelessWidget {
  const JournalYearPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<JournalController>();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSizes.lg,
        children: [
          _arrow(
            isVisible: controller.hasPrevious,
            icon: LucideIcons.chevronLeft,
            tooltip: context.l10n.previousYear,
            onPressed: controller.previous,
          ),
          Flexible(
            child: Semantics(
              liveRegion: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${controller.year.year}',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
          ),
          _arrow(
            isVisible: controller.hasNext,
            icon: LucideIcons.chevronRight,
            tooltip: context.l10n.nextYear,
            onPressed: controller.next,
          ),
        ],
      ),
    );
  }

  /// Sem outro ano, a seta some, mas guarda o lugar.
  Widget _arrow({
    required bool isVisible,
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) => Visibility(
    visible: isVisible,
    maintainSize: true,
    maintainState: true,
    maintainAnimation: true,
    child: AppIconButton(icon: icon, tooltip: tooltip, onPressed: onPressed),
  );
}

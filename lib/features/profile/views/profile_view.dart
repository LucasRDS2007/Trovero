import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/theme_controller.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';
import 'package:trovero/shared/widgets/app_segmented_picker.dart';

/// Área Perfil da `HomePage`. Os dados da conta entram na etapa de conta.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  static const List<(ThemeMode, String, IconData)> _themes = [
    (ThemeMode.system, 'Sistema', LucideIcons.smartphone),
    (ThemeMode.light, 'Claro', LucideIcons.sun),
    (ThemeMode.dark, 'Escuro', LucideIcons.moon),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + AppSizes.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageTitle(title: 'Perfil'),
          Container(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
            child: _appearance(context),
          ),
        ],
      ),
    );
  }

  Widget _appearance(BuildContext context) {
    final controller = context.watch<ThemeController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.sm,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Aparência',
            style: Theme.of(
              context,
            ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        AppSegmentedPicker(
          selected: controller.mode,
          onSelected: controller.setMode,
          options: [
            for (final (mode, label, icon) in _themes)
              (
                value: mode,
                label: label,
                icon: (color, size) => Icon(icon, color: color, size: size),
              ),
          ],
        ),
      ],
    );
  }
}

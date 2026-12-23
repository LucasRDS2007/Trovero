import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/views/login_page.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/profile/controllers/profile_controller.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/features/sync/views/sync_status_tile.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/theme_controller.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_confirm_dialog.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';
import 'package:trovero/shared/widgets/app_segmented_picker.dart';

/// Área Perfil da `HomePage`: a conta e a aparência do app.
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSizes.page,
              children: [_account(context), _appearance(context)],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final hasPending = context.read<SyncController>().pendingCount > 0;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Sair da conta?',
      message: hasPending
          ? 'Há alterações que ainda não foram para a nuvem. Elas se perdem se '
                'outra conta entrar neste celular.'
          : 'Para entrar de novo, você vai precisar de internet.',
      confirmLabel: 'Sair',
    );
    if (!confirmed || !context.mounted) return;

    await context.read<ProfileController>().signOut();
    if (!context.mounted) return;
    // A próxima pessoa a entrar começa pela tela inicial.
    context.read<HomeController>().select(HomeTab.categories);
    Navigator.pushNamedAndRemoveUntil(context, LoginPage.route, (_) => false);
  }

  Widget _account(BuildContext context) {
    final account = context.watch<ProfileController>().account;
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.xs,
      children: [
        _sectionTitle(context, 'Conta'),
        if (account != null) ...[
          if (account.name.isNotEmpty)
            Text(account.name, style: texts.titleLarge),
          Text(account.email, style: texts.bodyMedium),
        ],
        const SyncStatusTile(),
        const SizedBox(height: AppSizes.xs),
        AppButton(
          label: 'Sair da conta',
          outlined: true,
          onPressed: () => _signOut(context),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _appearance(BuildContext context) {
    final controller = context.watch<ThemeController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.sm,
      children: [
        _sectionTitle(context, 'Aparência'),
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

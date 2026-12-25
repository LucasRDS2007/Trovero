import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/views/login_page.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/profile/controllers/profile_controller.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/features/sync/views/sync_status_tile.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/theme_controller.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_confirm_dialog.dart';
import 'package:trovero/shared/widgets/app_notice.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';
import 'package:trovero/shared/widgets/app_segmented_picker.dart';

/// Área Perfil da `HomePage`: a conta, a aparência e o idioma do app.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  static List<(ThemeMode, String, IconData)> _themesIn(AppLocalizations l10n) =>
      [
        (ThemeMode.system, l10n.themeSystem, LucideIcons.smartphone),
        (ThemeMode.light, l10n.themeLight, LucideIcons.sun),
        (ThemeMode.dark, l10n.themeDark, LucideIcons.moon),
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
          AppPageTitle(title: context.l10n.profile),
          Container(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSizes.page,
              children: [
                _account(context),
                _appearance(context),
                _language(context),
                _deleteAccountButton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final pending = await context.read<SyncController>().flush();
    if (!context.mounted) return;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: context.l10n.signOutTitle,
      message: pending > 0
          ? context.l10n.signOutPendingMessage
          : context.l10n.signOutMessage,
      confirmLabel: pending > 0
          ? context.l10n.signOutAnyway
          : context.l10n.signOutConfirm,
    );
    if (!confirmed || !context.mounted) return;

    await context.read<ProfileController>().signOut();
    if (context.mounted) _leave(context);
  }

  void _leave(BuildContext context) {
    // A próxima pessoa a entrar começa pela tela inicial.
    context.read<HomeController>().select(HomeTab.categories);
    Navigator.pushNamedAndRemoveUntil(context, LoginPage.route, (_) => false);
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: context.l10n.deleteAccountTitle,
      message: context.l10n.deleteAccountMessage,
      confirmLabel: context.l10n.deleteAccountConfirm,
    );
    if (!confirmed || !context.mounted) return;

    final deleted = await context.read<ProfileController>().deleteAccount();
    if (!context.mounted) return;
    if (deleted) return _leave(context);
    AppNotice.show(
      ScaffoldMessenger.of(context),
      icon: LucideIcons.cloudOff,
      message: context.l10n.deleteAccountFailed,
    );
  }

  /// Fica por último e discreto: é raro e não tem volta.
  Widget _deleteAccountButton(BuildContext context) {
    final isDeleting = context.watch<ProfileController>().isDeleting;

    return TextButton(
      onPressed: isDeleting ? null : () => _deleteAccount(context),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.of(context).error,
        minimumSize: const Size.fromHeight(AppSizes.touchTarget),
      ),
      child: Text(
        isDeleting ? context.l10n.deletingAccount : context.l10n.deleteAccount,
      ),
    );
  }

  Widget _account(BuildContext context) {
    final account = context.watch<ProfileController>().account;
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.xs,
      children: [
        _sectionTitle(context, context.l10n.account),
        if (account != null) ...[
          if (account.name.isNotEmpty)
            Text(account.name, style: texts.titleLarge),
          Text(account.email, style: texts.bodyMedium),
        ],
        const SyncStatusTile(),
        const SizedBox(height: AppSizes.xs),
        AppButton(
          label: context.l10n.signOut,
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
        _sectionTitle(context, context.l10n.appearance),
        AppSegmentedPicker(
          selected: controller.mode,
          onSelected: controller.setMode,
          options: [
            for (final (mode, label, icon) in _themesIn(context.l10n))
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

  Widget _language(BuildContext context) {
    final controller = context.watch<LocaleController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.sm,
      children: [
        _sectionTitle(context, context.l10n.language),
        AppSegmentedPicker<Locale?>(
          selected: controller.locale,
          onSelected: controller.setLocale,
          options: [
            (
              value: null,
              label: context.l10n.languageSystem,
              icon: (color, size) =>
                  Icon(LucideIcons.smartphone, color: color, size: size),
            ),
            // Cada idioma aparece escrito nele mesmo.
            for (final locale in AppLocalizations.supportedLocales)
              (
                value: locale,
                label: lookupAppLocalizations(locale).languageName,
                icon: (color, size) =>
                    Icon(LucideIcons.languages, color: color, size: size),
              ),
          ],
        ),
      ],
    );
  }
}

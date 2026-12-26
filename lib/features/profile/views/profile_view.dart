import 'package:trovero/shared/firebase/usage_controller.dart';
import 'package:trovero/shared/widgets/app_switch_tile.dart';
import 'package:trovero/features/tutorial/views/how_to_use_page.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/auth/views/login_page.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/journal/views/widgets/journal_band.dart';
import 'package:trovero/features/profile/controllers/profile_controller.dart';
import 'package:trovero/features/sync/controllers/sync_controller.dart';
import 'package:trovero/features/sync/views/sync_status_tile.dart';
import 'package:trovero/shared/privacy_policy.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/theme_controller.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_choice_tile.dart';
import 'package:trovero/shared/widgets/app_confirm_dialog.dart';
import 'package:trovero/shared/widgets/app_notice.dart';
import 'package:trovero/shared/widgets/app_link_tile.dart';
import 'package:trovero/shared/widgets/app_page_title.dart';

/// Área Perfil da `HomePage`: o resumo do ano, a conta e as preferências.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  /// Tempo para ler o aviso antes de poder excluir a conta.
  static const int _deleteWaitSeconds = 5;

  static List<({ThemeMode value, String label, IconData icon})> _themesIn(
    AppLocalizations l10n,
  ) => [
    (
      value: ThemeMode.system,
      label: l10n.themeSystem,
      icon: LucideIcons.smartphone,
    ),
    (value: ThemeMode.light, label: l10n.themeLight, icon: LucideIcons.sun),
    (value: ThemeMode.dark, label: l10n.themeDark, icon: LucideIcons.moon),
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
          const JournalBand(),
          const SizedBox(height: AppSizes.page),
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
                _preferences(context),
                AppLinkTile(
                  icon: LucideIcons.graduationCap,
                  label: context.l10n.howToUse,
                  onTap: () => Navigator.pushNamed(context, HowToUsePage.route),
                ),
                AppLinkTile(
                  icon: LucideIcons.shieldCheck,
                  label: context.l10n.privacyPolicy,
                  onTap: () => PrivacyPolicy.open(context),
                ),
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
    context.read<UsageController>().refresh();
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
      waitSeconds: _deleteWaitSeconds,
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

  Widget _preferences(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.watch<ThemeController>();
    final language = context.watch<LocaleController>();
    final usage = context.watch<UsageController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(context, l10n.preferences),
        AppChoiceTile(
          label: l10n.theme,
          selected: theme.mode,
          onSelected: theme.setMode,
          options: _themesIn(l10n),
        ),
        AppChoiceTile<Locale?>(
          label: l10n.language,
          selected: language.locale,
          onSelected: language.setLocale,
          options: [
            (
              value: null,
              label: l10n.languageSystem,
              icon: LucideIcons.languages,
            ),
            // Cada idioma aparece escrito nele mesmo.
            for (final locale in AppLocalizations.supportedLocales)
              (
                value: locale,
                label: lookupAppLocalizations(locale).languageName,
                icon: LucideIcons.languages,
              ),
          ],
        ),
        const SizedBox(height: AppSizes.sm),
        AppSwitchTile(
          label: l10n.usageData,
          help: l10n.usageDataHelp,
          value: usage.isAllowed,
          onChanged: usage.setAllowed,
        ),
      ],
    );
  }
}

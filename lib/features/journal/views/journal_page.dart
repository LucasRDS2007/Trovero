import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/features/categories/controllers/categories_controller.dart';
import 'package:trovero/features/home/controllers/home_controller.dart';
import 'package:trovero/features/items/views/widgets/item_review_sheet.dart';
import 'package:trovero/features/journal/controllers/journal_controller.dart';
import 'package:trovero/features/journal/models/journal.dart';
import 'package:trovero/features/journal/views/widgets/journal_band.dart';
import 'package:trovero/features/journal/views/widgets/journal_card.dart';
import 'package:trovero/features/journal/views/widgets/journal_categories.dart';
import 'package:trovero/features/journal/views/widgets/journal_item_list.dart';
import 'package:trovero/features/journal/views/widgets/journal_numbers.dart';
import 'package:trovero/features/journal/views/widgets/journal_reactions.dart';
import 'package:trovero/features/journal/views/widgets/journal_year_picker.dart';
import 'package:trovero/features/share/views/share_card_page.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band_hero.dart';
import 'package:trovero/shared/widgets/app_header.dart';
import 'package:trovero/shared/widgets/app_invite_band.dart';

/// Suas joias: o que a pessoa concluiu, ano a ano.
class JournalPage extends StatelessWidget {
  const JournalPage({super.key});

  static const String route = '/journal';

  void _openCategories(BuildContext context) {
    context.read<HomeController>().select(HomeTab.categories);
    AppBandHero.skip(() => Navigator.pop(context));
  }

  void _share(BuildContext context, JournalYear year) {
    final ShareCard card = (
      build: (format) => JournalCard(year: year, format: format),
      photoCount: year.withPhoto.length,
      hasComment: false,
    );
    context.read<UsageLog>().log(UsageEvent.cardOpened, {
      'card': ShareCardKind.year,
    });
    Navigator.pushNamed(context, ShareCardPage.route, arguments: card);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<JournalController>();
    final journal = controller.journal;
    final year = controller.year;
    final color = context.watch<CategoriesController>().mainColorOf(year);
    final undated = controller.isCurrentYear ? journal.undated : const [];

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _header(context, journal, year, color)),
            if (journal.done.isEmpty)
              SliverToBoxAdapter(child: _invite(context))
            else ...[
              SliverToBoxAdapter(child: _summary(context, controller, color)),
              SliverList.builder(
                itemCount: year.months.length,
                itemBuilder: (context, index) {
                  final (:month, :items) = year.months[index];
                  return _section(
                    toBeginningOfSentenceCase(context.l10n.journalMonth(month)),
                    JournalItemList(items: items),
                  );
                },
              ),
              if (undated.isNotEmpty)
                SliverToBoxAdapter(
                  child: _section(
                    context.l10n.journalUndated,
                    hint: context.l10n.journalUndatedHint,
                    JournalItemList(
                      items: journal.undated,
                      onTap: (item) => ItemReviewSheet.show(context, item),
                    ),
                  ),
                ),
            ],
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.paddingOf(context).bottom + AppSizes.page,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(
    BuildContext context,
    Journal journal,
    JournalYear year,
    CategoryColor? color,
  ) {
    return AppBandHero.header(
      id: JournalBand.heroId,
      child: AppHeader(
        title: context.l10n.journalTitle,
        subtitle: journal.done.isEmpty
            ? null
            : context.l10n.journalTotal(journal.done.length),
        color: color,
        isLargeTitle: true,
        actions: [
          if (year.done.isNotEmpty)
            (
              icon: LucideIcons.share2,
              tooltip: context.l10n.share,
              onPressed: () => _share(context, year),
            ),
        ],
      ),
    );
  }

  Widget _invite(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSizes.xl),
    child: AppInviteBand(
      title: context.l10n.journalEmptyTitle,
      message: context.l10n.journalEmptyMessage,
      icon: LucideIcons.chevronRight,
      closed: true,
      onTap: () => _openCategories(context),
    ),
  );

  Widget _summary(
    BuildContext context,
    JournalController controller,
    CategoryColor? color,
  ) {
    final year = controller.year;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JournalYearPicker(),
        JournalNumbers(
          color: color,
          saved: year.createdCount,
          enjoying: controller.journal.enjoyingCount,
          done: year.done.length,
        ),
        if (year.withReaction.isNotEmpty)
          _section(
            context.l10n.journalReactions,
            JournalReactions(year: year, color: color),
          ),
        if (year.categories.length > 1)
          _section(
            context.l10n.journalByCategory,
            JournalCategories(year: year),
          ),
        if (year.done.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSizes.xl),
            child: Text(
              context.l10n.journalNothingInYear,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }

  Widget _section(String title, Widget child, {String? hint}) => Builder(
    builder: (context) {
      final texts = Theme.of(context).textTheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.xl,
              AppSizes.page,
              AppSizes.xl,
              AppSizes.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: texts.headlineSmall),
                ),
                if (hint != null) Text(hint, style: texts.bodyMedium),
              ],
            ),
          ),
          child,
        ],
      );
    },
  );
}

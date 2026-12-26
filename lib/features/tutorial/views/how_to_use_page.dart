import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/tutorial/models/app_tip.dart';
import 'package:trovero/features/tutorial/views/tip_page.dart';
import 'package:trovero/features/tutorial/views/tutorial_page.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_band_content.dart';
import 'package:trovero/shared/widgets/app_band_list.dart';
import 'package:trovero/shared/widgets/app_header.dart';

/// Como usar o Trovero: o tutorial e os recursos que ele não mostra, para consultar.
class HowToUsePage extends StatelessWidget {
  const HowToUsePage({super.key});

  static const String route = '/how-to-use';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHeader(
                title: context.l10n.howToUse,
                subtitle: context.l10n.howToUseHelp,
                style: AppHeaderStyle.flat,
              ),
              Transform.translate(
                // A primeira faixa se encaixa sobre a base do cabeçalho.
                offset: const Offset(0, -AppBand.slant),
                child: AppBandList(
                  firstIndex: 1,
                  bandHeight: AppBandContent.bandHeightOf(context),
                  bottomInset:
                      MediaQuery.paddingOf(context).bottom + AppSizes.page,
                  bands: [
                    _tutorial(context),
                    for (final tip in AppTip.values) _tip(context, tip),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBandData _tutorial(BuildContext context) => _band(
    colors: CategoryColor.bandOf(context, CategoryColor.yellow),
    icon: LucideIcons.graduationCap,
    title: context.l10n.tutorial,
    subtitle: context.l10n.tutorialSummary,
    onTap: () => Navigator.pushNamed(context, TutorialPage.route),
  );

  AppBandData _tip(BuildContext context, AppTip tip) => _band(
    id: tip.name,
    colors: CategoryColor.bandOf(context, tip.color),
    icon: tip.icon,
    title: tip.titleIn(context.l10n),
    subtitle: tip.summaryIn(context.l10n),
    onTap: () {
      context.read<UsageLog>().log(UsageEvent.tipOpened, {'tip': tip});
      Navigator.pushNamed(context, TipPage.route, arguments: tip);
    },
  );

  AppBandData _band({
    String? id,
    required BandColors colors,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) => AppBandData(
    id: id,
    color: colors.base,
    facetColor: colors.facet,
    onTap: onTap,
    child: AppBandContent(
      icon: icon,
      title: title,
      subtitle: subtitle,
      ink: colors.ink,
    ),
  );
}

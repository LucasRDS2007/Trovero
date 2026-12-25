import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/share/controllers/share_card_controller.dart';
import 'package:trovero/features/share/models/share_card_format.dart';
import 'package:trovero/features/share/views/widgets/share_card_frame.dart';
import 'package:trovero/features/share/views/widgets/share_card_photo_picker.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';
import 'package:trovero/shared/widgets/app_notice.dart';
import 'package:trovero/shared/widgets/app_segmented_picker.dart';
import 'package:trovero/shared/widgets/app_switch_tile.dart';

/// Um cartão, desenhado em cada formato, quantas fotos ele deixa escolher e se há um
/// comentário que a pessoa pode mostrar.
typedef ShareCard = ({
  Widget Function(ShareCardFormat format) build,
  int photoCount,
  bool hasComment,
});

/// Prévia de um cartão, com a escolha do formato e o envio para outro app.
class ShareCardPage extends StatefulWidget {
  const ShareCardPage({super.key, required this.card});

  final ShareCard card;

  static const String route = '/share-card';

  @override
  State<ShareCardPage> createState() => _ShareCardPageState();
}

class _ShareCardPageState extends State<ShareCardPage> {
  final _frame = GlobalKey<ShareCardFrameState>();

  Future<void> _send() async {
    final messenger = ScaffoldMessenger.of(context);
    final failure = context.l10n.shareCardFailed;
    final didSend = await context.read<ShareCardController>().send(
      _frame.currentState!.toPng,
    );
    if (didSend || !mounted) return;
    AppNotice.show(
      messenger,
      icon: LucideIcons.triangleAlert,
      message: failure,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ShareCardController>();
    final format = controller.format;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _title(context),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.xl),
                child: Center(
                  child: ShareCardFrame(
                    key: _frame,
                    format: format,
                    child: widget.card.build(format),
                  ),
                ),
              ),
            ),
            Container(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              padding: EdgeInsets.fromLTRB(
                AppSizes.xl,
                0,
                AppSizes.xl,
                MediaQuery.paddingOf(context).bottom + AppSizes.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSizes.md,
                children: [
                  if (widget.card.photoCount > 1)
                    ShareCardPhotoPicker(count: widget.card.photoCount),
                  if (widget.card.hasComment)
                    AppSwitchTile(
                      label: context.l10n.shareShowComment,
                      value: controller.showsComment,
                      onChanged: controller.setShowsComment,
                    ),
                  AppSegmentedPicker(
                    options: [
                      for (final option in ShareCardFormat.values)
                        (
                          value: option,
                          label: option.labelIn(context.l10n),
                          icon: (color, size) => Icon(
                            option == ShareCardFormat.story
                                ? LucideIcons.rectangleVertical
                                : LucideIcons.square,
                            color: color,
                            size: size,
                          ),
                        ),
                    ],
                    selected: format,
                    onSelected: controller.selectFormat,
                  ),
                  AppButton(
                    label: context.l10n.shareSend,
                    onPressed: controller.isSending ? null : _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, AppSizes.sm, AppSizes.xl, 0),
    child: Row(
      spacing: 4,
      children: [
        AppIconButton(
          icon: LucideIcons.x,
          tooltip: context.l10n.close,
          onPressed: () => Navigator.maybePop(context),
        ),
        Expanded(
          child: AppFittedTitle(
            context.l10n.share,
            style: Theme.of(context).textTheme.headlineSmall!,
            minFontSize: 20,
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/items/controllers/items_controller.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_button.dart';
import 'package:trovero/shared/widgets/app_text_field.dart';

/// Painel para anotar onde a pessoa parou. Em branco, tira a anotação.
class ItemProgressSheet extends StatefulWidget {
  const ItemProgressSheet._(this.item);

  final Item item;

  /// Cabe em uma linha nas listas.
  static const int _maxLength = 40;

  static Future<void> show(BuildContext context, Item item) {
    final colors = AppColors.of(context);
    return showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      barrierColor: colors.scrim,
      barrierLabel: context.l10n.close,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (_) => ItemProgressSheet._(item),
    );
  }

  @override
  State<ItemProgressSheet> createState() => _ItemProgressSheetState();
}

class _ItemProgressSheetState extends State<ItemProgressSheet> {
  late final _progress = TextEditingController(text: widget.item.progress);

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    await context.read<ItemsController>().setProgress(
      widget.item,
      _progress.text,
    );
    navigator.pop();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSizes.page,
        AppSizes.page,
        AppSizes.page,
        AppSizes.page +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.lg,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.l10n.progressQuestion,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          AppTextField(
            label: context.l10n.progress,
            hint: context.l10n.progressHint,
            controller: _progress,
            maxLength: ItemProgressSheet._maxLength,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
          AppButton(label: context.l10n.save, onPressed: _save),
        ],
      ),
    );
  }
}

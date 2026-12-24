import 'package:trovero/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';

/// Campo de busca em pílula, com lupa e botão de limpar.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = Theme.of(context).textTheme.titleMedium!;

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        autofocus: autofocus,
        autocorrect: false,
        textInputAction: TextInputAction.search,
        style: style.copyWith(color: colors.textPrimary),
        cursorColor: colors.primary,
        decoration: InputDecoration(
          hintText: hint,
          hintMaxLines: 1,
          hintStyle: style.copyWith(color: colors.textHint),
          filled: true,
          fillColor: colors.surface,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: AppSizes.lg),
            child: Icon(
              LucideIcons.search,
              size: 22,
              color: colors.textSecondary,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 50),
          suffixIcon: value.text.isEmpty
              ? null
              : AppIconButton(
                  icon: LucideIcons.x,
                  tooltip: context.l10n.clearSearch,
                  color: colors.textSecondary,
                  onPressed: controller.clear,
                ),
          border: _border(colors.border),
          enabledBorder: _border(colors.border),
          focusedBorder: _border(colors.focus, width: 3),
        ),
      ),
    );
  }

  OutlineInputBorder _border(
    Color color, {
    double width = AppSizes.borderWidth,
  }) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(27),
    borderSide: BorderSide(color: color, width: width),
  );
}

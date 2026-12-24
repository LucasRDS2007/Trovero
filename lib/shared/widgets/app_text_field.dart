import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';

/// Campo de texto com o rótulo sempre visível dentro da caixa.
///
/// ```dart
/// AppTextField(label: 'Nome', hint: 'Como quer ser chamado');
/// ```
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.ink,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;

  /// Retorna a mensagem de erro, ou `null` se o valor for válido.
  final String? Function(String?)? validator;

  final TextInputType? keyboardType;

  /// Esconde o texto digitado (senhas).
  final bool obscureText;

  /// Acima de 1, o campo cresce com o texto até esse limite.
  final int maxLines;

  /// Limite de letras. Ao chegar nele, o campo para de aceitar.
  final int? maxLength;

  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Cor do texto e do contorno sobre um fundo colorido, que aparece por trás.
  final Color? ink;

  static const double _labelTop = 11;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;
    final labelStyle = texts.labelSmall!.copyWith(color: ink);
    final border = ink?.withValues(alpha: .4) ?? colors.border;

    // Acompanha o tamanho de fonte do celular, para o rótulo não cobrir o texto.
    final labelHeight =
        MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) *
        labelStyle.height!;

    return MergeSemantics(
      child: Stack(
        children: [
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
            minLines: 1,
            maxLines: maxLines,
            obscureText: obscureText,
            autocorrect: !obscureText,
            enableSuggestions: !obscureText,
            textCapitalization: textCapitalization,
            textInputAction: maxLines > 1
                ? TextInputAction.newline
                : textInputAction,
            onFieldSubmitted: onSubmitted,
            inputFormatters: [
              if (maxLength != null)
                LengthLimitingTextInputFormatter(maxLength),
            ],
            style: texts.bodyLarge!.copyWith(color: ink),
            // Em campos com contorno, o padrão centraliza e ignora o espaço do rótulo.
            textAlignVertical: TextAlignVertical.bottom,
            cursorColor: ink ?? colors.primary,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: texts.bodyLarge!.copyWith(
                color: ink?.withValues(alpha: .7) ?? colors.textHint,
              ),
              errorStyle: texts.bodySmall!.copyWith(color: colors.error),
              errorMaxLines: 3,
              filled: true,
              fillColor: ink?.withValues(alpha: .06) ?? colors.surface,
              isDense: true,
              contentPadding: EdgeInsets.fromLTRB(
                AppSizes.xl,
                _labelTop + labelHeight + 2,
                AppSizes.xl,
                _labelTop,
              ),
              border: _border(border),
              enabledBorder: _border(border),
              focusedBorder: _border(ink ?? colors.focus, focused: true),
              errorBorder: _border(colors.error),
              focusedErrorBorder: _border(colors.error, focused: true),
            ),
          ),
          Positioned(
            left: AppSizes.xl,
            right: AppSizes.xl,
            top: _labelTop,
            child: IgnorePointer(
              child: Text(
                label,
                style: labelStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _border(Color color, {bool focused = false}) {
    return OutlineInputBorder(
      gapPadding: 0,
      borderRadius: BorderRadius.circular(AppSizes.fieldRadius),
      borderSide: BorderSide(
        color: color,
        width: focused ? AppSizes.borderWidth * 2 : AppSizes.borderWidth,
      ),
    );
  }
}

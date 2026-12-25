import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/l10n/l10n.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_icon_button.dart';

/// Campo de texto com o rótulo sempre visível dentro da caixa.
///
/// ```dart
/// AppTextField(label: 'Nome', hint: 'Como quer ser chamado');
/// ```
class AppTextField extends StatefulWidget {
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

  /// Campo de senha: esconde o texto, com um olho para mostrar.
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

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  static const double _labelTop = 11;

  bool _isTextVisible = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;
    final labelStyle = texts.labelSmall!.copyWith(color: widget.ink);
    final border = widget.ink?.withValues(alpha: .4) ?? colors.border;

    // Acompanha o tamanho de fonte do celular, para o rótulo não cobrir o texto.
    final labelHeight =
        MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) *
        labelStyle.height!;

    final lineStyle = texts.bodyLarge!;
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(lineStyle.fontSize!) *
        lineStyle.height!;
    final topPadding = _labelTop + labelHeight + 2;

    final field = MergeSemantics(
      child: Stack(
        children: [
          TextFormField(
            controller: widget.controller,
            validator: widget.validator,
            keyboardType: widget.maxLines > 1
                ? TextInputType.multiline
                : widget.keyboardType,
            minLines: 1,
            maxLines: widget.maxLines,
            obscureText: widget.obscureText && !_isTextVisible,
            autocorrect: !widget.obscureText,
            enableSuggestions: !widget.obscureText,
            textCapitalization: widget.textCapitalization,
            textInputAction: widget.maxLines > 1
                ? TextInputAction.newline
                : widget.textInputAction,
            onFieldSubmitted: widget.onSubmitted,
            inputFormatters: [
              if (widget.maxLength != null)
                LengthLimitingTextInputFormatter(widget.maxLength),
            ],
            style: texts.bodyLarge!.copyWith(color: widget.ink),
            // Em campos com contorno, o padrão centraliza e ignora o espaço do rótulo.
            textAlignVertical: TextAlignVertical.bottom,
            cursorColor: widget.ink ?? colors.primary,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: texts.bodyLarge!.copyWith(
                color: widget.ink?.withValues(alpha: .7) ?? colors.textHint,
              ),
              errorStyle: texts.bodySmall!.copyWith(color: colors.error),
              errorMaxLines: 3,
              filled: true,
              fillColor: widget.ink?.withValues(alpha: .06) ?? colors.surface,
              isDense: true,
              contentPadding: EdgeInsets.fromLTRB(
                AppSizes.xl,
                topPadding,
                widget.obscureText
                    ? AppSizes.touchTarget + AppSizes.sm
                    : AppSizes.xl,
                _labelTop,
              ),
              border: _border(border),
              enabledBorder: _border(border),
              focusedBorder: _border(widget.ink ?? colors.focus, focused: true),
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
                widget.label,
                style: labelStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
    if (!widget.obscureText) return field;

    return Stack(
      children: [
        field,
        // Só a altura da caixa: o erro aparece embaixo dela.
        Positioned(
          top: 0,
          right: AppSizes.xs,
          height: topPadding + lineHeight + _labelTop,
          // O "próximo" do teclado pula o olho.
          child: ExcludeFocus(
            child: AppIconButton(
              icon: _isTextVisible ? LucideIcons.eyeOff : LucideIcons.eye,
              tooltip: _isTextVisible
                  ? context.l10n.hidePassword
                  : context.l10n.showPassword,
              color: widget.ink ?? colors.textSecondary,
              onPressed: () => setState(() => _isTextVisible = !_isTextVisible),
            ),
          ),
        ),
      ],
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

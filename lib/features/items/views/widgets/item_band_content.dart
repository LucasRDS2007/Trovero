import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/models/item_status.dart';
import 'package:trovero/features/items/views/widgets/item_status_button.dart';
import 'package:trovero/features/items/views/widgets/item_wanted_mark.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';

/// Nome, começo da descrição e status de um item, dentro da faixa dele.
class ItemBandContent extends StatelessWidget {
  const ItemBandContent({
    super.key,
    required this.item,
    required this.ink,
    this.subtitle,
    this.statusNames,
    this.showProgress = false,
  });

  final Item item;
  final Color ink;

  /// Embaixo do nome. Sem ele, é o começo da descrição.
  final String? subtitle;

  /// Nomes dos status na categoria (ver `ItemStatus.nameIn`).
  final List<String>? statusNames;

  /// Em andamento, mostra onde a pessoa parou no lugar da descrição.
  final bool showProgress;

  static const double _minBandHeight = 116;
  static const double _gap = 2;

  /// Folga para o texto não encostar nas bordas inclinadas.
  static const double _breathing = 8;
  static const int _nameLines = 2;

  /// Abaixo disso, o status aparece só com o ícone, para sobrar espaço ao nome.
  static const double _minWidthForStatus = 300;

  /// Quanto da largura um nome de status comprido pode ocupar.
  static const double _maxStatusShare = .42;

  static const double _progressIconSize = 15;

  static TextStyle _nameStyle(BuildContext context) => Theme.of(
    context,
  ).textTheme.headlineSmall!.copyWith(fontSize: 26, height: 1.05);

  /// Altura da faixa: cabe um nome de duas linhas em qualquer tamanho de fonte.
  static double bandHeightOf(BuildContext context) =>
      math.max(_minBandHeight, _textHeight(context));

  /// Com foto, o status ganha uma linha própria.
  static double photoBandHeightOf(BuildContext context) => math.max(
    AppBand.photoHeight,
    _textHeight(context) +
        math.max(
          ItemStatusButton.height,
          _lineHeight(context, _small(context)),
        ),
  );

  static TextStyle _small(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall!;

  static double _lineHeight(BuildContext context, TextStyle style) =>
      (MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!)
          .ceilToDouble();

  static double _textHeight(BuildContext context) =>
      AppBand.padding.vertical +
      _lineHeight(context, _nameStyle(context)) * _nameLines +
      _gap +
      _lineHeight(context, _small(context)) +
      _breathing;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = item.photo != null;
    final small = _small(context).copyWith(color: ink);
    final progress = showProgress && item.status == ItemStatus.enjoying
        ? item.progress
        : null;
    final description = progress ?? subtitle ?? item.descriptionPreview;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Fonte grande ocupa mais espaço, como se a tela fosse mais estreita.
        final width =
            constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        return Row(
          spacing: AppSizes.md,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _gap,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: AppFittedTitle(
                          item.name,
                          style: _nameStyle(context).copyWith(color: ink),
                          maxLines: _nameLines,
                          minFontSize: 20,
                          isHeader: false,
                        ),
                      ),
                      ItemWantedMark(item: item),
                    ],
                  ),
                  if (description != null)
                    Row(
                      spacing: 5,
                      children: [
                        if (progress != null)
                          Icon(
                            LucideIcons.circlePlay,
                            size: _progressIconSize,
                            color: ink,
                          ),
                        Expanded(
                          child: Text(
                            description,
                            style: small,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  if (hasPhoto) _status(small),
                ],
              ),
            ),
            if (!hasPhoto)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.max(
                    ItemStatusButton.height,
                    constraints.maxWidth * _maxStatusShare,
                  ),
                ),
                child: _status(small, showName: width >= _minWidthForStatus),
              ),
          ],
        );
      },
    );
  }

  Widget _status(TextStyle style, {bool showName = true}) {
    return ItemStatusButton(
      status: item.status,
      names: statusNames,
      reaction: item.reaction,
      color: ink,
      nameStyle: showName ? style.copyWith(fontWeight: FontWeight.w600) : null,
    );
  }
}

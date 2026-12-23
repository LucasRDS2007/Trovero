import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:trovero/features/items/models/item.dart';
import 'package:trovero/features/items/views/widgets/item_status_icon.dart';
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
  });

  final Item item;
  final Color ink;

  /// Embaixo do nome. Sem ele, é o começo da descrição.
  final String? subtitle;

  /// Nomes dos status na categoria (ver `ItemStatus.nameIn`).
  final List<String>? statusNames;

  static const double _minBandHeight = 116;
  static const double _gap = 2;

  /// Entre o nome ou a descrição e o status, quando ele fica embaixo.
  static const double _statusGap = 10;

  /// Folga para o texto não encostar nas bordas inclinadas.
  static const double _breathing = 8;
  static const int _nameLines = 2;

  /// Abaixo disso, o status aparece só com o ícone, para sobrar espaço ao nome.
  static const double _minWidthForStatus = 300;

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
        _statusGap +
        _lineHeight(context, _small(context)) +
        _breathing,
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
    final description = subtitle ?? item.descriptionPreview;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Fonte grande ocupa mais espaço, como se a tela fosse mais estreita.
        final width =
            constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        return Row(
          spacing: AppSizes.xl,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _gap,
                children: [
                  AppFittedTitle(
                    item.name,
                    style: _nameStyle(context).copyWith(color: ink),
                    maxLines: _nameLines,
                    minFontSize: 20,
                    isHeader: false,
                  ),
                  if (description != null)
                    Text(
                      description,
                      style: small,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (hasPhoto)
                    Padding(
                      padding: const EdgeInsets.only(top: _statusGap - _gap),
                      child: _status(small),
                    ),
                ],
              ),
            ),
            if (!hasPhoto)
              _status(small, showName: width >= _minWidthForStatus),
          ],
        );
      },
    );
  }

  Widget _status(TextStyle style, {bool showName = true}) {
    final name = item.status.nameIn(statusNames);
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 7,
        children: [
          ItemStatusIcon(status: item.status, color: ink),
          if (showName)
            Flexible(
              child: Text(
                name,
                style: style.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}

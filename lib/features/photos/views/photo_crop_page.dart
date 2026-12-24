import 'package:trovero/l10n/l10n.dart';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:trovero/features/photos/controllers/photo_crop_controller.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_band.dart';
import 'package:trovero/shared/widgets/app_fitted_title.dart';
import 'package:trovero/shared/widgets/app_form_page.dart';
import 'package:trovero/shared/widgets/app_photo.dart';

/// O que a tela precisa: a foto, a proporção dela e o que mostrar na prévia.
typedef PhotoCropArguments = ({
  Photo photo,
  double imageRatio,
  String name,
  CategoryColor? color,
});

/// Tela de ajustar a foto ao recorte do app. Fecha devolvendo a [Photo], ou
/// nada se a pessoa desistir.
class PhotoCropPage extends StatelessWidget {
  const PhotoCropPage({super.key, required this.name, this.color});

  static const String route = '/photo-crop';

  final String name;
  final CategoryColor? color;

  /// Parte da altura da tela que a foto pode ocupar.
  static const double _maxHeightFactor = .45;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PhotoCropController>();

    return AppFormPage(
      title: context.l10n.adjustPhoto,
      submitLabel: context.l10n.usePhoto,
      onSubmit: () => Navigator.pop(context, controller.photo),
      preview: LayoutBuilder(
        builder: (context, constraints) {
          final width = math.min(
            constraints.maxWidth,
            MediaQuery.sizeOf(context).height *
                _maxHeightFactor *
                PhotoCrop.frameRatio,
          );
          return _CropFrame(
            controller: controller,
            size: Size(width, width / PhotoCrop.frameRatio),
          );
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.sm,
        children: [
          Text(
            context.l10n.photoCropHelp,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          _zoom(context, controller),
          _listPreview(context, controller.photo),
        ],
      ),
    );
  }

  Widget _zoom(BuildContext context, PhotoCropController controller) {
    final colors = AppColors.of(context);

    return Row(
      children: [
        Icon(LucideIcons.zoomOut, size: 22, color: colors.textSecondary),
        Expanded(
          child: Slider(
            value: controller.zoom,
            min: 1,
            max: PhotoCropController.maxZoom,
            onChanged: controller.zoomTo,
            semanticFormatterCallback: (zoom) =>
                context.l10n.zoomPercent((zoom * 100).round()),
          ),
        ),
        Icon(LucideIcons.zoomIn, size: 22, color: colors.textSecondary),
      ],
    );
  }

  Widget _listPreview(BuildContext context, Photo photo) {
    final colors = CategoryColor.bandOf(context, color);
    final texts = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.photoInList,
          style: texts.titleSmall!.copyWith(fontWeight: FontWeight.w600),
        ),
        ExcludeSemantics(
          child: AppBand(
            color: colors.base,
            photo: photo,
            minHeight: AppBand.photoHeight,
            closed: true,
            child: AppFittedTitle(
              name,
              style: texts.headlineSmall!.copyWith(color: colors.ink),
              minFontSize: 20,
            ),
          ),
        ),
      ],
    );
  }
}

/// A foto no formato dos detalhes, que se move com os dedos.
class _CropFrame extends StatefulWidget {
  const _CropFrame({required this.controller, required this.size});

  final PhotoCropController controller;
  final Size size;

  @override
  State<_CropFrame> createState() => _CropFrameState();
}

class _CropFrameState extends State<_CropFrame> {
  double _zoomAtStart = 1;

  void _update(ScaleUpdateDetails details) {
    final Size(:width, :height) = widget.size;
    final delta = details.focalPointDelta;
    final focus = details.localFocalPoint;
    widget.controller
      ..move(Offset(delta.dx / width, delta.dy / height))
      ..zoomTo(
        _zoomAtStart * details.scale,
        focus: Offset(focus.dx / width - .5, focus.dy / height - .5),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.photo,
      child: RawGestureDetector(
        gestures: {
          _EagerScaleRecognizer:
              GestureRecognizerFactoryWithHandlers<_EagerScaleRecognizer>(
                _EagerScaleRecognizer.new,
                (recognizer) => recognizer
                  ..onStart = ((_) => _zoomAtStart = widget.controller.zoom)
                  ..onUpdate = _update,
              ),
        },
        child: ClipPath(
          clipper: const _FrameClipper(),
          child: SizedBox.fromSize(
            size: widget.size,
            child: AppPhoto(widget.controller.photo),
          ),
        ),
      ),
    );
  }
}

/// Fica com o gesto logo no toque: arrastar a foto não rola a tela.
class _EagerScaleRecognizer extends ScaleGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// Mesma base inclinada da foto nos detalhes.
class _FrameClipper extends CustomClipper<Path> {
  const _FrameClipper();

  @override
  Path getClip(Size size) => Path()
    ..addPolygon([
      Offset.zero,
      Offset(size.width, 0),
      Offset(size.width, size.height),
      Offset(0, size.height - AppBand.slant),
    ], true);

  @override
  bool shouldReclip(_FrameClipper old) => false;
}

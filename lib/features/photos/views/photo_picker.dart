import 'package:trovero/l10n/l10n.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/features/photos/models/photo_reducer.dart';
import 'package:trovero/features/photos/views/photo_crop_page.dart';
import 'package:trovero/shared/models/photo.dart';
import 'package:trovero/shared/theme/category_color.dart';
import 'package:trovero/shared/widgets/app_notice.dart';
import 'package:trovero/shared/widgets/app_options_sheet.dart';

enum _PhotoAction { adjust, replace, remove }

/// Escolhe uma foto da galeria e abre o ajuste. Se já houver uma, pergunta antes
/// o que fazer com ela.
abstract final class PhotoPicker {
  /// Chama [onChanged] com a foto ajustada, ou com `null` para remover. Não
  /// chama se a pessoa desistir. [name] e [color] aparecem na prévia.
  static Future<void> show(
    BuildContext context, {
    required Photo? current,
    required ValueChanged<Photo?> onChanged,
    required String name,
    CategoryColor? color,
  }) async {
    // Senão, o teclado reabre ao voltar para um formulário.
    FocusManager.instance.primaryFocus?.unfocus();
    final action = current == null
        ? _PhotoAction.replace
        : await _askWhatToDo(context);
    if (action == null) return;
    if (action == _PhotoAction.remove) return onChanged(null);

    try {
      final photo = action == _PhotoAction.adjust
          ? current
          : await _pickFromGallery();
      if (photo == null) return;
      final imageRatio = await _ratioOf(photo.file);
      if (!context.mounted) return;

      final PhotoCropArguments arguments = (
        photo: photo,
        imageRatio: imageRatio,
        name: name,
        color: color,
      );
      final adjusted = await Navigator.pushNamed(
        context,
        PhotoCropPage.route,
        arguments: arguments,
      );
      if (adjusted is Photo) onChanged(adjusted);
    } catch (_) {
      // A galeria falhou ou o arquivo não é uma imagem que o app abre.
      if (!context.mounted) return;
      AppNotice.show(
        ScaffoldMessenger.of(context),
        icon: LucideIcons.imageOff,
        message: context.l10n.photoFailed,
      );
    }
  }

  static Future<Photo?> _pickFromGallery() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (picked == null) return null;
    return (file: await PhotoReducer.reduce(File(picked.path)), crop: null);
  }

  /// Largura dividida pela altura, já com a rotação da câmera aplicada.
  static Future<double> _ratioOf(File file) {
    final result = Completer<double>();
    final stream = FileImage(file).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        result.complete(info.image.width / info.image.height);
        info.dispose();
        stream.removeListener(listener);
      },
      onError: (error, stackTrace) {
        result.completeError(error, stackTrace);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return result.future;
  }

  static Future<_PhotoAction?> _askWhatToDo(BuildContext context) {
    return AppOptionsSheet.show(
      context,
      options: [
        AppSheetOption(
          value: _PhotoAction.adjust,
          icon: LucideIcons.crop,
          label: context.l10n.adjustPhoto,
        ),
        AppSheetOption(
          value: _PhotoAction.replace,
          icon: LucideIcons.image,
          label: context.l10n.replacePhoto,
        ),
        AppSheetOption(
          value: _PhotoAction.remove,
          icon: LucideIcons.trash2,
          label: context.l10n.removePhoto,
          isDestructive: true,
        ),
      ],
    );
  }
}

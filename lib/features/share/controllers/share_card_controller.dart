import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:trovero/shared/firebase/usage_event.dart';
import 'package:trovero/shared/firebase/usage_log.dart';
import 'package:trovero/features/share/models/image_share_repository.dart';
import 'package:trovero/features/share/models/share_card_format.dart';

/// Formato escolhido e envio de um cartão.
class ShareCardController extends ChangeNotifier {
  ShareCardController([this._usage = const NoUsageLog()]);

  static const ImageShareRepository _images = ImageShareRepository();
  final UsageLog _usage;

  ShareCardFormat get format => _format;
  ShareCardFormat _format = ShareCardFormat.story;

  /// Qual das fotos aparece, nos cartões que têm mais de uma.
  int get photoIndex => _photoIndex;
  int _photoIndex = 0;

  void selectPhoto(int index) {
    if (index == _photoIndex) return;
    _photoIndex = index;
    notifyListeners();
  }

  /// Desligado por padrão: o comentário só sai se a pessoa quiser.
  bool get showsComment => _showsComment;
  bool _showsComment = false;

  void setShowsComment(bool value) {
    _showsComment = value;
    notifyListeners();
  }

  bool get isSending => _isSending;
  bool _isSending = false;

  void selectFormat(ShareCardFormat format) {
    _format = format;
    notifyListeners();
  }

  /// Desenha a imagem com [draw] e abre a lista de apps. Devolve `false` se falhar.
  Future<bool> send(Future<Uint8List> Function() draw) async {
    if (_isSending) return true;
    _setSending(true);
    try {
      await _images.send(await draw());
      _usage.log(UsageEvent.cardShared, {
        'format': _format,
        'comment': _showsComment,
      });
      return true;
    } catch (error) {
      log('Falha ao compartilhar o cartão: $error');
      return false;
    } finally {
      _setSending(false);
    }
  }

  void _setSending(bool value) {
    _isSending = value;
    if (!_isDisposed) notifyListeners();
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

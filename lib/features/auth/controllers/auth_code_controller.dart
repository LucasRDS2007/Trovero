import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:trovero/features/auth/controllers/auth_form_controller.dart';

/// Telas que pedem um código enviado por e-mail: o campo e a espera para pedir
/// outro.
abstract class AuthCodeController extends AuthFormController {
  AuthCodeController(super.repository);

  /// O Supabase recusa um pedido antes disso.
  static const int resendDelay = 60;

  final TextEditingController code = TextEditingController();

  int _secondsToResend = 0;
  Timer? _timer;

  /// Quanto falta para poder pedir outro código.
  int get secondsToResend => _secondsToResend;

  /// Pede ao servidor para enviar um código.
  @protected
  Future<void> sendCode();

  Future<void> resendCode() async {
    if (_secondsToResend == 0) await run(sendCode);
  }

  /// Um código acabou de ser enviado.
  @protected
  void startResendDelay() {
    _timer?.cancel();
    _secondsToResend = resendDelay;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsToResend--;
      if (_secondsToResend == 0) timer.cancel();
      notifyListeners();
    });
  }

  @protected
  void clearResendDelay() {
    _timer?.cancel();
    _secondsToResend = 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    code.dispose();
    super.dispose();
  }
}

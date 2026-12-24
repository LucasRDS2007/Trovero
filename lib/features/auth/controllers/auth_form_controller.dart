import 'package:flutter/widgets.dart';
import 'package:trovero/features/auth/models/auth_failure.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';
import 'package:trovero/shared/storage/account_storage.dart';

/// O que as telas de entrar e de criar conta têm em comum: campos, validação,
/// espera e erro.
abstract class AuthFormController extends ChangeNotifier {
  AuthFormController(this.repository);

  @protected
  final AuthRepository repository;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _isBusy = false;
  AuthFailure? _error;
  bool _isDisposed = false;

  /// Os erros dos campos só aparecem depois da primeira tentativa; daí em
  /// diante, somem conforme a pessoa corrige.
  AutovalidateMode get autovalidateMode => _autovalidateMode;

  /// Esperando a resposta do servidor.
  bool get isBusy => _isBusy;

  /// Por que a última tentativa falhou.
  AuthFailure? get error => _error;

  /// Envia os dados já validados. Falha com [AuthFailure].
  @protected
  Future<void> send();

  /// Valida e envia. Retorna `true` se a pessoa entrou.
  Future<bool> submit() async {
    if (_isBusy) return false;
    if (!formKey.currentState!.validate()) {
      _autovalidateMode = AutovalidateMode.onUserInteraction;
      notifyListeners();
      return false;
    }

    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      await send();
      // Antes de abrir o app, para não mostrar dados de outra conta.
      final account = repository.account;
      if (account != null) await AccountStorage().claim(account.id);
      return true;
    } on AuthFailure catch (failure) {
      _error = failure;
      return false;
    } finally {
      _isBusy = false;
      // A tela pode ter sido fechada durante a espera.
      if (!_isDisposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    email.dispose();
    password.dispose();
    super.dispose();
  }
}

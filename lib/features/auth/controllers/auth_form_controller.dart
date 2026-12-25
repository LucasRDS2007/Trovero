import 'package:flutter/widgets.dart';
import 'package:trovero/features/auth/models/auth_failure.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';
import 'package:trovero/shared/storage/account_storage.dart';

/// O que as telas da conta têm em comum: campos, validação,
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

  /// Se a pessoa já pode ir para o app.
  @protected
  bool get hasEntered => repository.account != null;

  @protected
  bool get isDisposed => _isDisposed;

  /// Valida e envia. Retorna `true` se a pessoa entrou.
  Future<bool> submit() async {
    if (_isBusy) return false;
    if (!formKey.currentState!.validate()) {
      _autovalidateMode = AutovalidateMode.onUserInteraction;
      notifyListeners();
      return false;
    }
    return run(send);
  }

  /// Retorna `true` se a pessoa entrou.
  Future<bool> signInWithGoogle() => run(repository.signInWithGoogle);

  /// Faz [action] mostrando a espera e o erro. Retorna `true` se a pessoa entrou.
  @protected
  Future<bool> run(Future<void> Function() action) async {
    if (_isBusy) return false;
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      // Antes de abrir o app, para não mostrar dados de outra conta.
      if (!hasEntered) return false;
      await AccountStorage().claim(repository.account!.id);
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

  /// Em uma tela com etapas, a seguinte começa sem erros à mostra.
  @protected
  void startStep() {
    _autovalidateMode = AutovalidateMode.disabled;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    email.dispose();
    password.dispose();
    super.dispose();
  }
}

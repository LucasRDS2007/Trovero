import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trovero/features/auth/models/auth_failure.dart';

/// Dados da conta que aparecem no app.
typedef Account = ({String id, String name, String email});

/// Conta do usuário no Supabase. A sessão fica salva no aparelho, então o app
/// continua aberto na conta mesmo sem internet.
class AuthRepository {
  const AuthRepository();

  GoTrueClient get _auth => Supabase.instance.client.auth;

  /// A conta em uso, ou `null` se ninguém entrou.
  Account? get account {
    final user = _auth.currentUser;
    if (user == null) return null;
    return (
      id: user.id,
      name: user.userMetadata?['name'] as String? ?? '',
      email: user.email ?? '',
    );
  }

  /// Falha com [AuthFailure].
  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  /// Cria a conta e já entra. Falha com [AuthFailure].
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final response = await _auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );
    // Sem sessão, o Supabase está esperando a confirmação do e-mail.
    if (response.session == null) throw AuthFailure.needsConfirmation;
  });

  /// Envia por e-mail o código para trocar a senha. Não diz se a conta existe, para
  /// ninguém descobrir quem usa o app. Falha com [AuthFailure].
  Future<void> sendRecoveryCode(String email) =>
      _guard(() => _auth.resetPasswordForEmail(email));

  /// Entra na conta com o código recebido. Falha com [AuthFailure].
  Future<void> verifyRecoveryCode({
    required String email,
    required String code,
  }) => _guard(
    () => _auth.verifyOTP(email: email, token: code, type: OtpType.recovery),
  );

  /// Troca a senha da conta em uso. Falha com [AuthFailure].
  Future<void> changePassword(String password) =>
      _guard(() => _auth.updateUser(UserAttributes(password: password)));

  /// Guarda na conta o idioma dos e-mails. Se falhar, fica para a próxima vez que o
  /// app abrir.
  Future<void> saveLanguage(String language) async {
    final user = _auth.currentUser;
    if (user == null || user.userMetadata?['language'] == language) return;
    try {
      await _auth.updateUser(UserAttributes(data: {'language': language}));
    } on AuthException catch (error) {
      debugPrint('Idioma da conta não foi salvo: $error');
    }
  }

  /// Sai da conta neste aparelho, também sem internet.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on AuthException {
      // A sessão já saiu do aparelho; só faltou avisar o servidor.
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on AuthRetryableFetchException catch (error) {
      // Sem código de resposta, o pedido nem chegou ao servidor.
      if (error.statusCode == null) throw AuthFailure.offline;
      debugPrint('Falha no servidor de contas: $error');
      throw AuthFailure.serverError;
    } on AuthException catch (error) {
      throw AuthFailure.fromCode(error.code);
    }
  }
}

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trovero/features/auth/models/auth_failure.dart';
import 'package:trovero/shared/network/supabase_config.dart';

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

  static Future<void>? _googleReady;

  /// Entra com uma conta Google do celular, escolhida no painel do Android. Se a
  /// pessoa desistir, nada acontece. Falha com [AuthFailure].
  Future<void> signInWithGoogle() => _guard(() async {
    try {
      await (_googleReady ??= GoogleSignIn.instance.initialize(
        serverClientId: SupabaseConfig.googleClientId,
      ));
      final user = await GoogleSignIn.instance.authenticate();
      final idToken = user.authentication.idToken;
      if (idToken == null) throw AuthFailure.googleUnavailable;
      await _auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );
    } on GoogleSignInException catch (error) {
      // O Android também responde "canceled" quando falta algo no cadastro do app.
      debugPrint('Entrar com o Google: $error');
      if (error.code == GoogleSignInExceptionCode.canceled) return;
      _googleReady = null;
      throw AuthFailure.googleUnavailable;
    }
  });

  /// Cria a conta. Falha com [AuthFailure]; se for `emailNotConfirmed`, a conta foi
  /// criada, e falta o código que chega por e-mail, em [language].
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String language,
  }) => _guard(() async {
    final response = await _auth.signUp(
      email: email,
      password: password,
      data: {'name': name, 'language': language},
    );
    if (response.session != null) return;
    // Se a conta já existe, o Supabase responde como se desse certo, mas sem
    // nenhuma forma de entrar.
    if (response.user?.identities?.isEmpty ?? false) {
      throw AuthFailure.emailInUse;
    }
    throw AuthFailure.emailNotConfirmed;
  });

  /// Envia outro código para confirmar o e-mail. Falha com [AuthFailure].
  Future<void> resendEmailCode(String email) =>
      _guard(() => _auth.resend(email: email, type: OtpType.signup));

  /// Confirma o e-mail e entra na conta. Falha com [AuthFailure].
  Future<void> verifyEmailCode({required String email, required String code}) =>
      _guard(
        () => _auth.verifyOTP(email: email, token: code, type: OtpType.signup),
      );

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

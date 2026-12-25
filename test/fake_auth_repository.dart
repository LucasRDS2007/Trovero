import 'package:trovero/features/auth/models/auth_failure.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';

/// Conta de mentira, sem internet. Só aceita a senha [validPassword].
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.account});

  static const String validPassword = '12345678';
  static const Account marina = (
    id: 'marina',
    name: 'Marina',
    email: 'marina@email.com',
  );

  @override
  Account? account;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (password != validPassword) {
      throw AuthFailure.fromCode('invalid_credentials');
    }
    if (needsConfirmation) throw AuthFailure.emailNotConfirmed;
    account = (id: 'marina', name: 'Marina', email: email);
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String language,
  }) async {
    if (needsConfirmation) throw AuthFailure.emailNotConfirmed;
    account = (id: 'marina', name: name, email: email);
  }

  /// A conta espera o código do e-mail.
  bool needsConfirmation = false;

  @override
  Future<void> resendEmailCode(String email) async => codesSentTo.add(email);

  @override
  Future<void> verifyEmailCode({required String email, required String code}) =>
      verifyRecoveryCode(email: email, code: code);

  @override
  Future<void> signInWithGoogle() async => account = marina;

  static const String validCode = '123456';

  /// E-mails para onde um código foi enviado.
  final List<String> codesSentTo = [];
  String? newPassword;

  @override
  Future<void> sendRecoveryCode(String email) async => codesSentTo.add(email);

  @override
  Future<void> verifyRecoveryCode({
    required String email,
    required String code,
  }) async {
    if (code != validCode) throw AuthFailure.fromCode('otp_expired');
    account = (id: 'marina', name: 'Marina', email: email);
  }

  @override
  Future<void> changePassword(String password) async {
    if (password == validPassword) throw AuthFailure.fromCode('same_password');
    newPassword = password;
  }

  /// O idioma guardado na conta.
  String? language;

  @override
  Future<void> saveLanguage(String language) async => this.language = language;

  @override
  Future<void> signOut() async => account = null;
}

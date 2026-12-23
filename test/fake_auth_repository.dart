import 'package:trovero/features/auth/models/auth_failure.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';

/// Conta de mentira, sem internet. Só aceita a senha [validPassword].
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.account});

  static const String validPassword = '12345678';

  @override
  Account? account;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (password != validPassword) {
      throw AuthFailure.fromCode('invalid_credentials');
    }
    account = (name: 'Marina', email: email);
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async => account = (name: name, email: email);

  @override
  Future<void> signOut() async => account = null;
}

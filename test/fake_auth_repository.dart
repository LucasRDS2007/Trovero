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
    account = (id: 'marina', name: 'Marina', email: email);
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async => account = (id: 'marina', name: name, email: email);

  @override
  Future<void> signOut() async => account = null;
}

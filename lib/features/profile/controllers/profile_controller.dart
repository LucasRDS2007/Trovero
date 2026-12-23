import 'package:flutter/foundation.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';

/// Dados da conta e ação de sair, para a área Perfil.
class ProfileController extends ChangeNotifier {
  ProfileController(this._auth) : account = _auth.account;

  final AuthRepository _auth;

  final Account? account;

  Future<void> signOut() => _auth.signOut();
}

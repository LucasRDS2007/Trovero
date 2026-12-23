import 'package:flutter/foundation.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';
import 'package:trovero/shared/storage/account_storage.dart';

/// Dados da conta e ação de sair, para a área Perfil.
class ProfileController extends ChangeNotifier {
  ProfileController(this._auth) : account = _auth.account;

  final AuthRepository _auth;

  final Account? account;

  /// Sai da conta e tira os dados dela do aparelho.
  Future<void> signOut() async {
    await _auth.signOut();
    await AccountStorage().clear();
  }
}

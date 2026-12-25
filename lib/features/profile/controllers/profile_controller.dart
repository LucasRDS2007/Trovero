import 'package:flutter/foundation.dart';
import 'package:trovero/features/auth/models/auth_repository.dart';
import 'package:trovero/features/sync/models/cloud_repository.dart';
import 'package:trovero/shared/storage/account_storage.dart';

/// Dados da conta e ações de sair e excluir, para a área Perfil.
class ProfileController extends ChangeNotifier {
  ProfileController(this._auth, this._cloud) : account = _auth.account;

  final AuthRepository _auth;
  final CloudRepository _cloud;
  bool _isDeleting = false;
  bool _isDisposed = false;

  final Account? account;

  /// Esperando a nuvem apagar a conta.
  bool get isDeleting => _isDeleting;

  /// Sai da conta e tira os dados dela do aparelho.
  Future<void> signOut() async {
    await _auth.signOut();
    await AccountStorage().clear();
  }

  /// Apaga a conta da nuvem e tudo dela do aparelho. Se a nuvem falhar, retorna
  /// `false`, e a pessoa continua na conta.
  Future<bool> deleteAccount() async {
    if (_isDeleting) return false;
    _setDeleting(true);
    try {
      await _cloud.deleteAccount(account!.id);
      await signOut();
      return true;
    } catch (error) {
      debugPrint('A conta não foi excluída: $error');
      return false;
    } finally {
      _setDeleting(false);
    }
  }

  void _setDeleting(bool value) {
    _isDeleting = value;
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

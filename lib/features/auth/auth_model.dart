import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

/// Signed in or not. The token goes to secure storage and nowhere else.
class AuthModel extends ChangeNotifier {
  AuthModel(this._repo, this._store, {String? token})
    : _signedIn = token != null;

  final AuthRepository _repo;
  final SecureStore _store;
  bool _signedIn;

  bool get signedIn => _signedIn;

  /// Throws ApiException; the login screen shows it.
  Future<void> signIn(String username, String password) async {
    final token = await _repo.signIn(username, password);
    await _store.saveToken(token);
    _signedIn = true;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _store.clear();
    _signedIn = false;
    notifyListeners();
  }
}

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

/// Signs in and out. The token goes straight to secure storage (R29); the
/// screen only learns whether it worked.
class AuthModel extends ChangeNotifier {
  AuthModel(this._repo, this._store);

  final AuthRepository _repo;
  final SecureStore _store;

  bool _busy = false;
  bool get busy => _busy;

  ApiException? _error;
  ApiException? get error => _error;

  /// True when signed in. A second call while one is in flight is ignored,
  /// so a double tap sends one request (R26).
  Future<bool> signIn(String username, String password) async {
    if (_busy) return false;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final token = await _repo.login(username.trim(), password);
      await _store.writeToken(token);
      return true;
    } on ApiException catch (e) {
      _error = e;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() => _store.deleteToken();
}

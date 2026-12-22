import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/storage/storage_keys.dart';
import '../models/session.dart';
import '../repositories/auth_repository.dart';

/// Auth state (F3): token in secure storage → the app opens signed in;
/// sign out deletes it and the auth gate shows Login.
class AccountNotifier extends ChangeNotifier {
  AccountNotifier(this._auth, this._store);

  final AuthRepository _auth;
  final SecureStore _store;

  Session? session;
  bool isLoading = false;
  String? error;

  bool get isSignedIn => session != null;

  /// Called before runApp, so the first frame is already the right screen.
  Future<void> restore() async {
    final token = await _store.read(StorageKeys.token);
    final email = await _store.read(StorageKeys.email);
    session = token == null
        ? null
        : Session(email: email ?? 'unknown', token: token);
    notifyListeners();
  }

  /// Returns true on success. A second tap while in flight is ignored.
  Future<bool> signIn(String email, String password) async {
    if (isLoading) return false;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _auth.signIn(email, password);
      await _store.write(StorageKeys.token, result.token);
      await _store.write(StorageKeys.email, result.email);
      session = result;
      return true;
    } on ApiException catch (e) {
      error = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _store.delete(StorageKeys.token);
    await _store.delete(StorageKeys.email);
    session = null;
    notifyListeners();
  }
}

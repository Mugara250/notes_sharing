import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../repositories/auth_repository.dart';

class AuthState extends ChangeNotifier {
  AuthState(this._repo);

  final AuthRepository _repo;

  bool _busy = false;
  String? _error;

  bool get busy => _busy;
  String? get error => _error;
  User? get currentUser => _repo.currentUser;
  Stream<User?> get userChanges => _repo.userChanges();
  Stream<User?> get authStateChanges => _repo.authStateChanges();

  /// Returns true on success; otherwise [error] holds a friendly message.
  Future<bool> signIn(String email, String password) =>
      _run(() => _repo.signIn(email: email, password: password));

  Future<bool> signUp(String displayName, String email, String password) =>
      _run(
        () => _repo.signUp(
          displayName: displayName,
          email: email,
          password: password,
        ),
      );

  Future<void> signOut() => _repo.signOut();

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}

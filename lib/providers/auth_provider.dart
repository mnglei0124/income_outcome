import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AppAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _isOfflineMode = false;
  bool _isMockLoggedIn = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isOfflineMode => _isOfflineMode;
  bool get isLoggedIn => _isMockLoggedIn || _user != null;

  AppAuthProvider() {
    _authService.authStateChanges.listen((user) {
      if (!_isOfflineMode) {
        _user = user;
        notifyListeners();
      }
    });
  }

  void setOfflineMode(bool value) {
    _isOfflineMode = value;
    _authService.isOffline = value;
    if (!value) _isMockLoggedIn = false;
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.registerWithEmail(
          name: name, email: email, password: password);
      if (_isOfflineMode) _isMockLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _mapError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      if (_isOfflineMode) {
        _isMockLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = 'Алдаа гарлаа';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signInWithEmail(email: email, password: password);
      if (_isOfflineMode) _isMockLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _mapError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      if (_isOfflineMode) {
        _isMockLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = 'Алдаа гарлаа';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final cred = await _authService.signInWithGoogle();
      if (_isOfflineMode) _isMockLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return _isOfflineMode || cred != null;
    } catch (e) {
      if (_isOfflineMode) {
        _isMockLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = 'Google нэвтрэлт амжилтгүй боллоо';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _isMockLoggedIn = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _mapError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Энэ и-мэйл бүртгэлтэй байна';
      case 'invalid-email':
        return 'И-мэйл хаяг буруу байна';
      case 'weak-password':
        return 'Нууц үг хэтэрхий богино байна';
      case 'user-not-found':
        return 'Хэрэглэгч олдсонгүй';
      case 'wrong-password':
        return 'Нууц үг буруу байна';
      case 'invalid-credential':
        return 'И-мэйл эсвэл нууц үг буруу байна';
      default:
        return 'Алдаа гарлаа. Дахин оролдоно уу.';
    }
  }
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../repositories/user_repository.dart';

class AuthProvider extends ChangeNotifier {
  final UserRepository _userRepository;

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  AuthProvider({UserRepository? userRepository})
    : _userRepository = userRepository ?? UserRepository();

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Dipanggil pada Splash Screen untuk memeriksa status autentikasi Firebase.
  Future<bool> checkAuthSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      final User? firebaseUser = _userRepository.currentFirebaseUser;
      if (firebaseUser != null) {
        _currentUser = await _userRepository.getOrCreateProfileFromSession(
          firebaseUser,
        );
      } else {
        _currentUser = null;
      }
      _errorMessage = null;
    } catch (e) {
      _currentUser = null;
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
    return isAuthenticated;
  }

  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _userRepository.signIn(
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String nim,
    required String studyProgram,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _userRepository.registerUser(
        name: name,
        nim: nim,
        studyProgram: studyProgram,
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String nim,
    required String studyProgram,
  }) async {
    final UserModel? active = _currentUser;
    if (active == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _userRepository.updateProfile(
        current: active,
        name: name,
        nim: nim,
        studyProgram: studyProgram,
      );
      return true;
    } catch (_) {
      _errorMessage =
          'Gagal memperbarui profil pengguna. Periksa koneksi internet Anda.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _userRepository.sendPasswordReset(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _userRepository.signOut();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }
}

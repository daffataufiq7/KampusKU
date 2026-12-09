import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class UserRepository {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  UserRepository({AuthService? authService, FirestoreService? firestoreService})
    : _authService = authService ?? AuthService(),
      _firestoreService = firestoreService ?? FirestoreService();

  User? get currentFirebaseUser => _authService.currentUser;

  Future<UserModel> registerUser({
    required String name,
    required String nim,
    required String studyProgram,
    required String email,
    required String password,
  }) async {
    final UserCredential credential = await _authService.registerWithEmail(
      email: email,
      password: password,
    );

    final User? firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw const AppAuthException('Gagal membuat sesi akun pengguna.');
    }

    await firebaseUser.updateDisplayName(name.trim());

    final DateTime now = DateTime.now();
    final UserModel profile = UserModel(
      uid: firebaseUser.uid,
      name: name.trim(),
      email: email.trim(),
      nim: nim.trim(),
      studyProgram: studyProgram.trim(),
      createdAt: now,
      updatedAt: now,
    );

    // Menyimpan profil mahasiswa ke Cloud Firestore TANPA menyimpan password.
    await _firestoreService.saveUserProfile(profile);
    return profile;
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final UserCredential credential = await _authService.signInWithEmail(
      email: email,
      password: password,
    );
    final User? firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw const AppAuthException('Sesi pengguna tidak ditemukan.');
    }

    return getOrCreateProfileFromSession(firebaseUser);
  }

  Future<UserModel> getOrCreateProfileFromSession(User firebaseUser) async {
    try {
      final UserModel? existing = await _firestoreService.getUserProfile(
        firebaseUser.uid,
      );
      if (existing != null) {
        return existing;
      }
    } catch (_) {
      // Apabila pembacaan Firestore terkendala koneksi sesaat, gunakan informasi sesi dasar.
      final DateTime now = DateTime.now();
      return UserModel(
        uid: firebaseUser.uid,
        name:
            firebaseUser.displayName ??
            firebaseUser.email?.split('@').first ??
            'Mahasiswa',
        email: firebaseUser.email ?? '',
        nim: '-',
        studyProgram: 'S-1 Teknologi Informasi',
        createdAt: now,
        updatedAt: now,
      );
    }

    final DateTime now = DateTime.now();
    final UserModel fallback = UserModel(
      uid: firebaseUser.uid,
      name:
          firebaseUser.displayName ??
          firebaseUser.email?.split('@').first ??
          'Mahasiswa',
      email: firebaseUser.email ?? '',
      nim: '-',
      studyProgram: 'S-1 Teknologi Informasi',
      createdAt: now,
      updatedAt: now,
    );

    try {
      await _firestoreService.saveUserProfile(fallback);
    } catch (_) {}

    return fallback;
  }

  Future<UserModel> updateProfile({
    required UserModel current,
    required String name,
    required String nim,
    required String studyProgram,
  }) async {
    final UserModel updated = current.copyWith(
      name: name.trim(),
      nim: nim.trim(),
      studyProgram: studyProgram.trim(),
      updatedAt: DateTime.now(),
    );

    await _firestoreService.saveUserProfile(updated);
    await _authService.currentUser?.updateDisplayName(name.trim());
    return updated;
  }

  Future<void> sendPasswordReset(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }
}

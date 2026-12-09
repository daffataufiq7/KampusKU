import 'package:firebase_auth/firebase_auth.dart';

class AppAuthException implements Exception {
  final String message;
  const AppAuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final FirebaseAuth? _injectedAuth;

  AuthService({FirebaseAuth? firebaseAuth}) : _injectedAuth = firebaseAuth;

  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(_translateAuthError(e.code));
    } catch (_) {
      throw const AppAuthException(
        'Gagal terhubung ke layanan autentikasi. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(_translateAuthError(e.code));
    } catch (_) {
      throw const AppAuthException(
        'Gagal mendaftarkan akun. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(_translateAuthError(e.code));
    } catch (_) {
      throw const AppAuthException(
        'Gagal mengirim tautan pemulihan kata sandi. Coba beberapa saat lagi.',
      );
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _translateAuthError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi yang Anda masukkan salah.';
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan gunakan email lain atau masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan. Hubungi pengelola sistem.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan gagal. Silakan tunggu beberapa menit.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Periksa jaringan perangkat Anda.';
      default:
        return 'Autentikasi tidak berhasil ($code). Silakan coba kembali.';
    }
  }
}

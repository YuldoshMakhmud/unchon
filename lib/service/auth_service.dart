import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Admin email
  static const String adminEmail = 'yuldoshmakhmud@gmail.com';

  /// Hozirgi foydalanuvchi
  static User? get currentUser => _auth.currentUser;

  /// Auth state stream
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Foydalanuvchi login bo'lganmi
  static bool get isLoggedIn => _auth.currentUser != null;

  /// Admin mi
  static bool get isAdmin {
    final user = _auth.currentUser;
    return user != null && user.email == adminEmail;
  }

  /// Email/password bilan kirish
  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Email/password bilan ro'yxatdan o'tish
  static Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Chiqish
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Firebase Auth xatoliklarni o'zbekchaga tarjima qilish
  static String getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Foydalanuvchi topilmadi';
      case 'wrong-password':
        return 'Parol noto\'g\'ri';
      case 'email-already-in-use':
        return 'Bu email allaqachon ro\'yxatdan o\'tgan';
      case 'weak-password':
        return 'Parol juda oddiy (kamida 6 belgi)';
      case 'invalid-email':
        return 'Email formati noto\'g\'ri';
      case 'too-many-requests':
        return 'Juda ko\'p urinish. Keyinroq qayta urinib ko\'ring';
      case 'invalid-credential':
        return 'Email yoki parol noto\'g\'ri';
      default:
        return 'Xatolik yuz berdi: $code';
    }
  }
}

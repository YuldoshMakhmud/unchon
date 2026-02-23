import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<AppUser?> get authStateStream;
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> signUp({required String email, required String password});
  Future<void> signOut();
  AppUser? getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  AuthRemoteDataSourceImpl({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  @override
  Stream<AppUser?> get authStateStream =>
      _firebaseAuth.authStateChanges().map((user) {
        if (user == null) return null;
        return AppUserModel.fromFirebaseUser(user).toEntity();
      });

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AppUserModel.fromFirebaseUser(credential.user!).toEntity();
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        code: e.code,
        message: _getErrorMessage(e.code),
      );
    }
  }

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AppUserModel.fromFirebaseUser(credential.user!).toEntity();
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        code: e.code,
        message: _getErrorMessage(e.code),
      );
    }
  }

  @override
  Future<void> signOut() => _firebaseAuth.signOut();

  @override
  AppUser? getCurrentUser() {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return AppUserModel.fromFirebaseUser(user).toEntity();
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Foydalanuvchi topilmadi';
      case 'wrong-password':
        return "Parol noto'g'ri";
      case 'email-already-in-use':
        return "Bu email allaqachon ro'yxatdan o'tgan";
      case 'weak-password':
        return 'Parol juda oddiy (kamida 6 belgi)';
      case 'invalid-email':
        return "Email formati noto'g'ri";
      case 'too-many-requests':
        return "Juda ko'p urinish. Keyinroq qayta urinib ko'ring";
      case 'invalid-credential':
        return "Email yoki parol noto'g'ri";
      default:
        return 'Xatolik yuz berdi: $code';
    }
  }
}

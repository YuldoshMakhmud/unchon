import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/app_user.dart';

class AppUserModel {
  final String uid;
  final String email;
  final bool isAdmin;

  const AppUserModel({
    required this.uid,
    required this.email,
    required this.isAdmin,
  });

  factory AppUserModel.fromFirebaseUser(User user) {
    return AppUserModel(
      uid: user.uid,
      email: user.email ?? '',
      isAdmin: user.email == AppStrings.adminEmail,
    );
  }

  AppUser toEntity() => AppUser(uid: uid, email: email, isAdmin: isAdmin);
}

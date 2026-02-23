import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignInParams {
  final String email;
  final String password;
  const SignInParams({required this.email, required this.password});
}

class SignIn {
  final AuthRepository _repository;
  SignIn(this._repository);

  Future<AppUser> call(SignInParams params) => _repository.signIn(
        email: params.email,
        password: params.password,
      );
}

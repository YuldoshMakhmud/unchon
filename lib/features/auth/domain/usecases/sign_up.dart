import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignUpParams {
  final String email;
  final String password;
  const SignUpParams({required this.email, required this.password});
}

class SignUp {
  final AuthRepository _repository;
  SignUp(this._repository);

  Future<AppUser> call(SignUpParams params) => _repository.signUp(
        email: params.email,
        password: params.password,
      );
}

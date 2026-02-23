import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class GetAuthStateStream {
  final AuthRepository _repository;
  GetAuthStateStream(this._repository);

  Stream<AppUser?> call() => _repository.authStateStream;
}

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  AuthRepositoryImpl({required AuthRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Stream<AppUser?> get authStateStream => _remoteDataSource.authStateStream;

  @override
  Future<AppUser> signIn({required String email, required String password}) =>
      _remoteDataSource.signIn(email: email, password: password);

  @override
  Future<AppUser> signUp({required String email, required String password}) =>
      _remoteDataSource.signUp(email: email, password: password);

  @override
  Future<void> signOut() => _remoteDataSource.signOut();

  @override
  AppUser? getCurrentUser() => _remoteDataSource.getCurrentUser();
}

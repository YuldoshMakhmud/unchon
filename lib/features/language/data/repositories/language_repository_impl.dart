import '../../domain/entities/app_language.dart';
import '../../domain/repositories/language_repository.dart';
import '../datasources/language_local_data_source.dart';

class LanguageRepositoryImpl implements LanguageRepository {
  final LanguageLocalDataSource _dataSource;
  LanguageRepositoryImpl({required LanguageLocalDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<AppLanguage> getSavedLanguage() => _dataSource.getSavedLanguage();

  @override
  Future<void> saveLanguage(AppLanguage language) =>
      _dataSource.saveLanguage(language);
}

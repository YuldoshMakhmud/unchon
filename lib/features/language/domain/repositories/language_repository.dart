import '../entities/app_language.dart';

abstract class LanguageRepository {
  Future<AppLanguage> getSavedLanguage();
  Future<void> saveLanguage(AppLanguage language);
}

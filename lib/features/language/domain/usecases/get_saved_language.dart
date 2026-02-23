import '../entities/app_language.dart';
import '../repositories/language_repository.dart';

class GetSavedLanguage {
  final LanguageRepository _repository;
  GetSavedLanguage(this._repository);

  Future<AppLanguage> call() => _repository.getSavedLanguage();
}

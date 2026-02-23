import '../entities/app_language.dart';
import '../repositories/language_repository.dart';

class SaveLanguage {
  final LanguageRepository _repository;
  SaveLanguage(this._repository);

  Future<void> call(AppLanguage language) => _repository.saveLanguage(language);
}

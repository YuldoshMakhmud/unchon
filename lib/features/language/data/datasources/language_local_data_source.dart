import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/app_language.dart';

abstract class LanguageLocalDataSource {
  Future<AppLanguage> getSavedLanguage();
  Future<void> saveLanguage(AppLanguage language);
}

class LanguageLocalDataSourceImpl implements LanguageLocalDataSource {
  @override
  Future<AppLanguage> getSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final code =
        prefs.getString(AppStrings.selectedLanguageKey) ??
        AppStrings.defaultLanguageCode;
    return AppLanguage.fromCode(code);
  }

  @override
  Future<void> saveLanguage(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppStrings.selectedLanguageKey, language.code);
  }
}

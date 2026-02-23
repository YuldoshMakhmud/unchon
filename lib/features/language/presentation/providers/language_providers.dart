import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/language_local_data_source.dart';
import '../../data/repositories/language_repository_impl.dart';
import '../../domain/entities/app_language.dart';
import '../../domain/repositories/language_repository.dart';
import '../../domain/usecases/get_saved_language.dart';
import '../../domain/usecases/save_language.dart';

// --- Data source provider ---
final languageLocalDataSourceProvider = Provider<LanguageLocalDataSource>(
  (ref) => LanguageLocalDataSourceImpl(),
);

// --- Repository provider ---
final languageRepositoryProvider = Provider<LanguageRepository>(
  (ref) => LanguageRepositoryImpl(
    dataSource: ref.watch(languageLocalDataSourceProvider),
  ),
);

// --- Selected language notifier ---
class SelectedLanguageNotifier extends AsyncNotifier<AppLanguage> {
  @override
  Future<AppLanguage> build() {
    return GetSavedLanguage(ref.read(languageRepositoryProvider)).call();
  }

  Future<void> setLanguage(AppLanguage language) async {
    await SaveLanguage(ref.read(languageRepositoryProvider)).call(language);
    state = AsyncData(language);
  }
}

final selectedLanguageProvider =
    AsyncNotifierProvider<SelectedLanguageNotifier, AppLanguage>(
  SelectedLanguageNotifier.new,
);

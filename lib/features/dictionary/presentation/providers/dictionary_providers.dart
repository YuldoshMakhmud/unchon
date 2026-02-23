import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/dictionary_local_data_source.dart';
import '../../domain/entities/dictionary_word.dart';
import '../../domain/usecases/search_dictionary.dart';

final dictionaryLocalDataSourceProvider = Provider<DictionaryLocalDataSource>(
  (ref) => DictionaryLocalDataSourceImpl(),
);

final dictionaryWordsProvider = Provider.family<List<DictionaryWord>,
    SearchDictionaryParams>(
  (ref, params) => SearchDictionary(
    ref.watch(dictionaryLocalDataSourceProvider).getAllWords(),
  ).call(params),
);

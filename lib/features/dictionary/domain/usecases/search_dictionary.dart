import '../entities/dictionary_word.dart';

class SearchDictionaryParams {
  final String query;
  final String category; // 'all' yoki category nomi
  const SearchDictionaryParams({required this.query, required this.category});
}

class SearchDictionary {
  final List<DictionaryWord> _allWords;
  SearchDictionary(this._allWords);

  List<DictionaryWord> call(SearchDictionaryParams params) {
    var words = _allWords;

    if (params.category != 'all') {
      words = words.where((w) => w.category == params.category).toList();
    }

    if (params.query.isNotEmpty) {
      final q = params.query.toLowerCase();
      words = words
          .where(
            (w) =>
                w.ko.toLowerCase().contains(q) ||
                w.uz.toLowerCase().contains(q) ||
                w.ru.toLowerCase().contains(q) ||
                w.vi.toLowerCase().contains(q),
          )
          .toList();
    }

    return words;
  }
}

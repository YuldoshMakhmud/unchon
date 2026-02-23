import 'package:flutter_test/flutter_test.dart';
import 'package:unchonapp/features/dictionary/domain/entities/dictionary_word.dart';
import 'package:unchonapp/features/dictionary/domain/usecases/search_dictionary.dart';

void main() {
  final words = [
    const DictionaryWord(ko: '정지', uz: "To'xtash", ru: 'Стоп', vi: 'Dừng lại', category: 'signs', emoji: '🛑'),
    const DictionaryWord(ko: '주의', uz: 'Diqqat', ru: 'Внимание', vi: 'Chú ý', category: 'signs', emoji: '⚠️'),
    const DictionaryWord(ko: '운전면허', uz: 'Haydovchilik guvohnomasi', ru: 'Водительское удостоверение', vi: 'Giấy phép lái xe', category: 'rules', emoji: '📋'),
  ];

  late SearchDictionary usecase;

  setUp(() {
    usecase = SearchDictionary(words);
  });

  group('SearchDictionary', () {
    test('category=all bo\'lsa hammasini qaytaradi', () {
      final result = usecase.call(
        const SearchDictionaryParams(query: '', category: 'all'),
      );
      expect(result.length, 3);
    });

    test('category filtri ishlaydi', () {
      final result = usecase.call(
        const SearchDictionaryParams(query: '', category: 'signs'),
      );
      expect(result.length, 2);
      expect(result.every((w) => w.category == 'signs'), true);
    });

    test('qidiruv bo\'yicha filtr qiladi (korean)', () {
      final result = usecase.call(
        const SearchDictionaryParams(query: '정지', category: 'all'),
      );
      expect(result.length, 1);
      expect(result.first.ko, '정지');
    });

    test('qidiruv bo\'yicha filtr qiladi (uzbek)', () {
      final result = usecase.call(
        const SearchDictionaryParams(query: 'diqqat', category: 'all'),
      );
      expect(result.length, 1);
      expect(result.first.uz, 'Diqqat');
    });

    test('qidiruv va category birgalikda ishlaydi', () {
      final result = usecase.call(
        const SearchDictionaryParams(query: '주의', category: 'signs'),
      );
      expect(result.length, 1);
    });

    test('mos kelmaganida bo\'sh qaytaradi', () {
      final result = usecase.call(
        const SearchDictionaryParams(query: 'xyz_notfound', category: 'all'),
      );
      expect(result, isEmpty);
    });
  });
}

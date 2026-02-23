class DictionaryWord {
  final String ko;
  final String uz;
  final String ru;
  final String vi;
  final String category;
  final String emoji;
  final String? pronunciation;
  final String? example;

  const DictionaryWord({
    required this.ko,
    required this.uz,
    required this.ru,
    required this.vi,
    required this.category,
    required this.emoji,
    this.pronunciation,
    this.example,
  });

  String getText(String languageCode) {
    switch (languageCode) {
      case 'uz':
        return uz;
      case 'ru':
        return ru;
      case 'vi':
        return vi;
      default:
        return ko;
    }
  }
}

class Answer {
  final String id;
  final Map<String, String> answerText;

  const Answer({required this.id, required this.answerText});

  String getText(String languageCode) =>
      answerText[languageCode] ?? answerText['ko'] ?? '';
}

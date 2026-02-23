import 'answer.dart';

enum QuestionType { text, image, video }

class Question {
  final String id;
  final QuestionType type;
  final Map<String, String> questionText;
  final List<Answer> answers;
  final String correctAnswerId;
  final Map<String, String> explanation;
  final String category;
  final String? imageUrl;
  final String? videoUrl;

  const Question({
    required this.id,
    required this.type,
    required this.questionText,
    required this.answers,
    required this.correctAnswerId,
    required this.explanation,
    required this.category,
    this.imageUrl,
    this.videoUrl,
  });

  String getQuestionText(String languageCode) =>
      questionText[languageCode] ?? questionText['ko'] ?? '';

  String getExplanation(String languageCode) =>
      explanation[languageCode] ?? explanation['ko'] ?? '';
}

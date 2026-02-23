import 'question_result.dart';

class TestResult {
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final double percentage;
  final bool passed;
  final DateTime completedAt;
  final String languageCode;
  final List<QuestionResult> questionResults;

  const TestResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.percentage,
    required this.passed,
    required this.completedAt,
    required this.languageCode,
    required this.questionResults,
  });
}

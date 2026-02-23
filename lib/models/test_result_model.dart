import 'question_model.dart';

class TestResult {
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final double percentage;
  final bool passed;
  final DateTime completedAt;
  final TestLanguage language;
  final List<QuestionResult> questionResults;

  TestResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.percentage,
    required this.passed,
    required this.completedAt,
    required this.language,
    required this.questionResults,
  });

  Map<String, dynamic> toJson() => {
    'totalQuestions': totalQuestions,
    'correctAnswers': correctAnswers,
    'wrongAnswers': wrongAnswers,
    'percentage': percentage,
    'passed': passed,
    'completedAt': completedAt.toIso8601String(),
    'language': language.code,
    'questionResults': questionResults.map((q) => q.toJson()).toList(),
  };

  factory TestResult.fromJson(Map<String, dynamic> json) => TestResult(
    totalQuestions: json['totalQuestions'],
    correctAnswers: json['correctAnswers'],
    wrongAnswers: json['wrongAnswers'],
    percentage: json['percentage'],
    passed: json['passed'],
    completedAt: DateTime.parse(json['completedAt']),
    language: TestLanguage.values.firstWhere((e) => e.code == json['language']),
    questionResults: (json['questionResults'] as List)
        .map((q) => QuestionResult.fromJson(q))
        .toList(),
  );
}

class QuestionResult {
  final String questionId;
  final String userAnswerId;
  final String correctAnswerId;
  final bool isCorrect;

  QuestionResult({
    required this.questionId,
    required this.userAnswerId,
    required this.correctAnswerId,
    required this.isCorrect,
  });

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'userAnswerId': userAnswerId,
    'correctAnswerId': correctAnswerId,
    'isCorrect': isCorrect,
  };

  factory QuestionResult.fromJson(Map<String, dynamic> json) => QuestionResult(
    questionId: json['questionId'],
    userAnswerId: json['userAnswerId'],
    correctAnswerId: json['correctAnswerId'],
    isCorrect: json['isCorrect'],
  );
}

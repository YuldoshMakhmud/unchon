import '../../domain/entities/test_result.dart';
import 'question_result_model.dart';

class TestResultModel {
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final double percentage;
  final bool passed;
  final DateTime completedAt;
  final String languageCode;
  final List<QuestionResultModel> questionResults;

  const TestResultModel({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.percentage,
    required this.passed,
    required this.completedAt,
    required this.languageCode,
    required this.questionResults,
  });

  factory TestResultModel.fromJson(Map<String, dynamic> json) =>
      TestResultModel(
        totalQuestions: json['totalQuestions'] as int,
        correctAnswers: json['correctAnswers'] as int,
        wrongAnswers: json['wrongAnswers'] as int,
        percentage: (json['percentage'] as num).toDouble(),
        passed: json['passed'] as bool,
        completedAt: DateTime.parse(json['completedAt'] as String),
        languageCode: json['languageCode'] as String? ?? 'ko',
        questionResults: (json['questionResults'] as List? ?? [])
            .map((q) =>
                QuestionResultModel.fromJson(q as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'totalQuestions': totalQuestions,
        'correctAnswers': correctAnswers,
        'wrongAnswers': wrongAnswers,
        'percentage': percentage,
        'passed': passed,
        'completedAt': completedAt.toIso8601String(),
        'languageCode': languageCode,
        'questionResults': questionResults.map((q) => q.toJson()).toList(),
      };

  TestResult toEntity() => TestResult(
        totalQuestions: totalQuestions,
        correctAnswers: correctAnswers,
        wrongAnswers: wrongAnswers,
        percentage: percentage,
        passed: passed,
        completedAt: completedAt,
        languageCode: languageCode,
        questionResults: questionResults.map((q) => q.toEntity()).toList(),
      );

  factory TestResultModel.fromEntity(TestResult entity) => TestResultModel(
        totalQuestions: entity.totalQuestions,
        correctAnswers: entity.correctAnswers,
        wrongAnswers: entity.wrongAnswers,
        percentage: entity.percentage,
        passed: entity.passed,
        completedAt: entity.completedAt,
        languageCode: entity.languageCode,
        questionResults: entity.questionResults
            .map((q) => QuestionResultModel.fromEntity(q))
            .toList(),
      );
}

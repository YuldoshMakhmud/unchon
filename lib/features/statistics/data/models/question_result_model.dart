import '../../domain/entities/question_result.dart';

class QuestionResultModel {
  final String questionId;
  final String userAnswerId;
  final String correctAnswerId;
  final bool isCorrect;

  const QuestionResultModel({
    required this.questionId,
    required this.userAnswerId,
    required this.correctAnswerId,
    required this.isCorrect,
  });

  factory QuestionResultModel.fromJson(Map<String, dynamic> json) =>
      QuestionResultModel(
        questionId: json['questionId'] as String,
        userAnswerId: json['userAnswerId'] as String,
        correctAnswerId: json['correctAnswerId'] as String,
        isCorrect: json['isCorrect'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'userAnswerId': userAnswerId,
        'correctAnswerId': correctAnswerId,
        'isCorrect': isCorrect,
      };

  QuestionResult toEntity() => QuestionResult(
        questionId: questionId,
        userAnswerId: userAnswerId,
        correctAnswerId: correctAnswerId,
        isCorrect: isCorrect,
      );

  factory QuestionResultModel.fromEntity(QuestionResult entity) =>
      QuestionResultModel(
        questionId: entity.questionId,
        userAnswerId: entity.userAnswerId,
        correctAnswerId: entity.correctAnswerId,
        isCorrect: entity.isCorrect,
      );
}

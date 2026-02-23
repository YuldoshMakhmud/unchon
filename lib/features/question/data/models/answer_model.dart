import '../../domain/entities/answer.dart';

class AnswerModel {
  final String id;
  final Map<String, String> answerText;

  const AnswerModel({required this.id, required this.answerText});

  factory AnswerModel.fromJson(Map<String, dynamic> json) => AnswerModel(
        id: json['id'] as String,
        answerText: Map<String, String>.from(json['answerText'] as Map),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'answerText': answerText,
      };

  Answer toEntity() => Answer(id: id, answerText: answerText);
}

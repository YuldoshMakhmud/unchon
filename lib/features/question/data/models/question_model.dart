import '../../domain/entities/question.dart';
import 'answer_model.dart';

class QuestionModel {
  final String id;
  final String type;
  final Map<String, String> questionText;
  final List<AnswerModel> answers;
  final String correctAnswerId;
  final Map<String, String> explanation;
  final String category;
  final String? imageUrl;
  final String? videoUrl;

  const QuestionModel({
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

  factory QuestionModel.fromJson(Map<String, dynamic> json) => QuestionModel(
        id: json['id'] as String,
        type: json['type'] as String? ?? 'text',
        questionText: Map<String, String>.from(json['questionText'] as Map),
        answers: (json['answers'] as List)
            .map((a) => AnswerModel.fromJson(a as Map<String, dynamic>))
            .toList(),
        correctAnswerId: json['correctAnswerId'] as String,
        explanation: Map<String, String>.from(json['explanation'] as Map),
        category: json['category'] as String? ?? '',
        imageUrl: json['imageUrl'] as String?,
        videoUrl: json['videoUrl'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'questionText': questionText,
        'answers': answers.map((a) => a.toJson()).toList(),
        'correctAnswerId': correctAnswerId,
        'explanation': explanation,
        'category': category,
        'imageUrl': imageUrl,
        'videoUrl': videoUrl,
      };

  Question toEntity() => Question(
        id: id,
        type: _parseType(type),
        questionText: questionText,
        answers: answers.map((a) => a.toEntity()).toList(),
        correctAnswerId: correctAnswerId,
        explanation: explanation,
        category: category,
        imageUrl: imageUrl,
        videoUrl: videoUrl,
      );

  static QuestionType _parseType(String type) {
    switch (type) {
      case 'image':
        return QuestionType.image;
      case 'video':
        return QuestionType.video;
      default:
        return QuestionType.text;
    }
  }
}

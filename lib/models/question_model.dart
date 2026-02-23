class Question {
  final String id;
  final QuestionType type;
  final Map<String, String> questionText; // ko, uz, ru, vi
  final List<Answer> answers;
  final String correctAnswerId;
  final Map<String, String> explanation;
  final String category;
  final String? imageUrl;
  final String? videoUrl;

  Question({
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

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      type: _getQuestionType(json['type']),
      questionText: Map<String, String>.from(json['questionText']),
      answers: (json['answers'] as List)
          .map((a) => Answer.fromJson(a))
          .toList(),
      correctAnswerId: json['correctAnswerId'],
      explanation: Map<String, String>.from(json['explanation']),
      category: json['category'],
      imageUrl: json['imageUrl'],
      videoUrl: json['videoUrl'],
    );
  }

  static QuestionType _getQuestionType(String type) {
    switch (type) {
      case 'text':
        return QuestionType.text;
      case 'image':
        return QuestionType.image;
      case 'video':
        return QuestionType.video;
      default:
        return QuestionType.text;
    }
  }

  String getQuestionText(String languageCode) {
    return questionText[languageCode] ?? questionText['ko']!;
  }

  String getExplanation(String languageCode) {
    return explanation[languageCode] ?? explanation['ko']!;
  }
}

class Answer {
  final String id;
  final Map<String, String> answerText;

  Answer({required this.id, required this.answerText});

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(
      id: json['id'],
      answerText: Map<String, String>.from(json['answerText']),
    );
  }

  String getAnswerText(String languageCode) {
    return answerText[languageCode] ?? answerText['ko']!;
  }
}

enum QuestionType { text, image, video }

enum TestLanguage {
  korean, // ko
  uzbek, // uz
  russian, // ru
  vietnamese, // vi
}

extension TestLanguageExtension on TestLanguage {
  String get displayName {
    switch (this) {
      case TestLanguage.korean:
        return '한국어 (Korean)';
      case TestLanguage.uzbek:
        return 'O\'zbek (Uzbek)';
      case TestLanguage.russian:
        return 'Русский (Russian)';
      case TestLanguage.vietnamese:
        return 'Tiếng Việt (Vietnamese)';
    }
  }

  String get code {
    switch (this) {
      case TestLanguage.korean:
        return 'ko';
      case TestLanguage.uzbek:
        return 'uz';
      case TestLanguage.russian:
        return 'ru';
      case TestLanguage.vietnamese:
        return 'vi';
    }
  }

  String get flag {
    switch (this) {
      case TestLanguage.korean:
        return '🇰🇷';
      case TestLanguage.uzbek:
        return '🇺🇿';
      case TestLanguage.russian:
        return '🇷🇺';
      case TestLanguage.vietnamese:
        return '🇻🇳';
    }
  }
}

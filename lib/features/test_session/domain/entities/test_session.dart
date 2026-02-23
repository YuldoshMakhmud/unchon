import '../../../question/domain/entities/question.dart';
import 'question_attempt.dart';

class TestSession {
  final List<Question> questions;
  final int currentIndex;
  final String? selectedAnswerId;
  final bool showExplanation;
  final List<QuestionAttempt> attempts;
  final bool isFinished;

  const TestSession({
    required this.questions,
    required this.currentIndex,
    required this.selectedAnswerId,
    required this.showExplanation,
    required this.attempts,
    required this.isFinished,
  });

  Question get currentQuestion => questions[currentIndex];
  bool get isLastQuestion => currentIndex == questions.length - 1;
  int get correctCount => attempts.where((a) => a.isCorrect).length;
  double get percentage =>
      questions.isEmpty ? 0 : (correctCount / questions.length) * 100;

  TestSession copyWith({
    List<Question>? questions,
    int? currentIndex,
    String? selectedAnswerId,
    bool? showExplanation,
    List<QuestionAttempt>? attempts,
    bool? isFinished,
    bool clearSelectedAnswerId = false,
  }) {
    return TestSession(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedAnswerId: clearSelectedAnswerId
          ? null
          : (selectedAnswerId ?? this.selectedAnswerId),
      showExplanation: showExplanation ?? this.showExplanation,
      attempts: attempts ?? this.attempts,
      isFinished: isFinished ?? this.isFinished,
    );
  }
}

class QuestionResult {
  final String questionId;
  final String userAnswerId;
  final String correctAnswerId;
  final bool isCorrect;

  const QuestionResult({
    required this.questionId,
    required this.userAnswerId,
    required this.correctAnswerId,
    required this.isCorrect,
  });
}

class QuestionAttempt {
  final String questionId;
  final String userAnswerId;
  final String correctAnswerId;
  final bool isCorrect;

  const QuestionAttempt({
    required this.questionId,
    required this.userAnswerId,
    required this.correctAnswerId,
    required this.isCorrect,
  });
}

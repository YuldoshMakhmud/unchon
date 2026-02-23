import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../question/domain/entities/question.dart';
import '../../../statistics/domain/entities/question_result.dart';
import '../../../statistics/domain/entities/test_result.dart';
import '../../../statistics/domain/usecases/save_test_result.dart';
import '../../../statistics/presentation/providers/statistics_providers.dart';
import '../../domain/entities/question_attempt.dart';
import '../../domain/entities/test_session.dart';
import '../../../../core/constants/app_strings.dart';

class TestSessionNotifier extends Notifier<TestSession?> {
  @override
  TestSession? build() => null;

  void startSession(List<Question> questions) {
    state = TestSession(
      questions: questions,
      currentIndex: 0,
      selectedAnswerId: null,
      showExplanation: false,
      attempts: const [],
      isFinished: false,
    );
  }

  void selectAnswer(String answerId) {
    final session = state;
    if (session == null || session.selectedAnswerId != null) return;

    final question = session.currentQuestion;
    final isCorrect = answerId == question.correctAnswerId;

    state = session.copyWith(
      selectedAnswerId: answerId,
      showExplanation: true,
      attempts: [
        ...session.attempts,
        QuestionAttempt(
          questionId: question.id,
          userAnswerId: answerId,
          correctAnswerId: question.correctAnswerId,
          isCorrect: isCorrect,
        ),
      ],
    );
  }

  void nextQuestion() {
    final session = state;
    if (session == null) return;

    if (!session.isLastQuestion) {
      state = session.copyWith(
        currentIndex: session.currentIndex + 1,
        showExplanation: false,
        clearSelectedAnswerId: true,
      );
    } else {
      state = session.copyWith(isFinished: true);
    }
  }

  Future<void> saveResult(String languageCode) async {
    final session = state;
    if (session == null) return;

    final result = TestResult(
      totalQuestions: session.questions.length,
      correctAnswers: session.correctCount,
      wrongAnswers: session.questions.length - session.correctCount,
      percentage: session.percentage,
      passed: session.percentage >= AppStrings.passThreshold,
      completedAt: DateTime.now(),
      languageCode: languageCode,
      questionResults: session.attempts
          .map(
            (a) => QuestionResult(
              questionId: a.questionId,
              userAnswerId: a.userAnswerId,
              correctAnswerId: a.correctAnswerId,
              isCorrect: a.isCorrect,
            ),
          )
          .toList(),
    );

    await SaveTestResult(ref.read(statisticsRepositoryProvider)).call(result);

    // Statistika providerlarini yangilash
    ref.invalidate(testResultsProvider);
    ref.invalidate(statisticsSummaryProvider);
  }

  void reset() => state = null;
}

final testSessionProvider =
    NotifierProvider<TestSessionNotifier, TestSession?>(
  TestSessionNotifier.new,
);

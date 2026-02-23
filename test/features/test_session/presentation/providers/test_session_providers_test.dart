import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:unchonapp/features/statistics/domain/entities/statistics_summary.dart';
import 'package:unchonapp/features/statistics/domain/entities/test_result.dart';
import 'package:unchonapp/features/statistics/presentation/providers/statistics_providers.dart';
import 'package:unchonapp/features/test_session/presentation/providers/test_session_providers.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/test_data.dart';

class FakeTestResult extends Fake implements TestResult {}

void main() {
  late ProviderContainer container;
  late MockStatisticsRepository mockStatsRepo;

  setUpAll(() {
    registerFallbackValue(FakeTestResult());
  });

  setUp(() {
    mockStatsRepo = MockStatisticsRepository();
    container = ProviderContainer(
      overrides: [
        statisticsRepositoryProvider.overrideWithValue(mockStatsRepo),
      ],
    );
  });

  tearDown(() => container.dispose());

  group('TestSessionNotifier', () {
    test('boshlang\'ich state null', () {
      expect(container.read(testSessionProvider), isNull);
    });

    test('startSession — session yaratadi', () {
      container
          .read(testSessionProvider.notifier)
          .startSession([tQuestion, tQuestion2]);

      final session = container.read(testSessionProvider);
      expect(session, isNotNull);
      expect(session!.questions.length, 2);
      expect(session.currentIndex, 0);
      expect(session.selectedAnswerId, isNull);
      expect(session.isFinished, false);
    });

    test('selectAnswer to\'g\'ri javob — isCorrect true', () {
      container.read(testSessionProvider.notifier).startSession([tQuestion]);
      container.read(testSessionProvider.notifier).selectAnswer('A');

      final session = container.read(testSessionProvider)!;
      expect(session.selectedAnswerId, 'A');
      expect(session.showExplanation, true);
      expect(session.attempts.first.isCorrect, true);
      expect(session.correctCount, 1);
    });

    test('selectAnswer noto\'g\'ri javob — isCorrect false', () {
      container.read(testSessionProvider.notifier).startSession([tQuestion]);
      container.read(testSessionProvider.notifier).selectAnswer('B');

      final session = container.read(testSessionProvider)!;
      expect(session.attempts.first.isCorrect, false);
      expect(session.correctCount, 0);
    });

    test('selectAnswer ikki marta bosilmaydi', () {
      container.read(testSessionProvider.notifier).startSession([tQuestion]);
      container.read(testSessionProvider.notifier).selectAnswer('A');
      container.read(testSessionProvider.notifier).selectAnswer('B');

      final session = container.read(testSessionProvider)!;
      expect(session.selectedAnswerId, 'A');
      expect(session.attempts.length, 1);
    });

    test('nextQuestion — keyingi savolga o\'tadi', () {
      container
          .read(testSessionProvider.notifier)
          .startSession([tQuestion, tQuestion2]);
      container.read(testSessionProvider.notifier).selectAnswer('A');
      container.read(testSessionProvider.notifier).nextQuestion();

      final session = container.read(testSessionProvider)!;
      expect(session.currentIndex, 1);
      expect(session.selectedAnswerId, isNull);
      expect(session.showExplanation, false);
    });

    test('nextQuestion oxirgi savolda isFinished true', () {
      container.read(testSessionProvider.notifier).startSession([tQuestion]);
      container.read(testSessionProvider.notifier).selectAnswer('A');
      container.read(testSessionProvider.notifier).nextQuestion();

      final session = container.read(testSessionProvider)!;
      expect(session.isFinished, true);
    });

    test('percentage to\'g\'ri hisoblanadi', () {
      container
          .read(testSessionProvider.notifier)
          .startSession([tQuestion, tQuestion2]);
      container.read(testSessionProvider.notifier).selectAnswer('A'); // correct
      container.read(testSessionProvider.notifier).nextQuestion();
      container.read(testSessionProvider.notifier).selectAnswer('B'); // wrong

      final session = container.read(testSessionProvider)!;
      expect(session.percentage, 50.0);
    });

    test('saveResult — statisticsRepository chaqiriladi', () async {
      when(() => mockStatsRepo.saveTestResult(any())).thenAnswer((_) async {});
      when(() => mockStatsRepo.getTestResults()).thenAnswer((_) async => []);
      when(() => mockStatsRepo.getStatisticsSummary())
          .thenAnswer((_) async => StatisticsSummary.empty);

      container.read(testSessionProvider.notifier).startSession([tQuestion]);
      container.read(testSessionProvider.notifier).selectAnswer('A');

      await container.read(testSessionProvider.notifier).saveResult('uz');

      verify(() => mockStatsRepo.saveTestResult(any())).called(1);
    });

    test('reset — state null bo\'ladi', () {
      container.read(testSessionProvider.notifier).startSession([tQuestion]);
      container.read(testSessionProvider.notifier).reset();

      expect(container.read(testSessionProvider), isNull);
    });
  });
}

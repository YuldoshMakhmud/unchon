import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:unchonapp/features/statistics/data/models/test_result_model.dart';
import 'package:unchonapp/features/statistics/data/repositories/statistics_repository_impl.dart';
import 'package:unchonapp/features/statistics/domain/entities/statistics_summary.dart';
import 'package:unchonapp/features/statistics/domain/entities/test_result.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/test_data.dart';

class FakeTestResultModel extends Fake implements TestResultModel {}

void main() {
  late MockStatisticsLocalDataSource mockDataSource;
  late StatisticsRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(FakeTestResultModel());
  });

  setUp(() {
    mockDataSource = MockStatisticsLocalDataSource();
    repository = StatisticsRepositoryImpl(dataSource: mockDataSource);
  });

  group('getTestResults', () {
    test('model entityga to\'g\'ri o\'giradi', () async {
      final model = TestResultModel.fromEntity(tTestResult);
      when(() => mockDataSource.getTestResults())
          .thenAnswer((_) async => [model]);

      final results = await repository.getTestResults();

      expect(results.length, 1);
      expect(results.first.percentage, 70.0);
      expect(results.first.passed, true);
    });
  });

  group('saveTestResult', () {
    test('dataSource.saveTestResult chaqiriladi', () async {
      when(() => mockDataSource.saveTestResult(any())).thenAnswer((_) async {});

      await repository.saveTestResult(tTestResult);

      verify(() => mockDataSource.saveTestResult(any())).called(1);
    });
  });

  group('getStatisticsSummary', () {
    test('natijalar bo\'sh bo\'lsa empty qaytaradi', () async {
      when(() => mockDataSource.getTestResults()).thenAnswer((_) async => []);

      final summary = await repository.getStatisticsSummary();

      expect(summary.totalTests, StatisticsSummary.empty.totalTests);
    });

    test('to\'g\'ri hisoblaydi', () async {
      final passed = TestResult(
        totalQuestions: 10,
        correctAnswers: 7,
        wrongAnswers: 3,
        percentage: 70.0,
        passed: true,
        completedAt: DateTime(2024, 1, 1),
        languageCode: 'uz',
        questionResults: const [],
      );
      final failed = TestResult(
        totalQuestions: 10,
        correctAnswers: 4,
        wrongAnswers: 6,
        percentage: 40.0,
        passed: false,
        completedAt: DateTime(2024, 1, 2),
        languageCode: 'uz',
        questionResults: const [],
      );

      when(() => mockDataSource.getTestResults()).thenAnswer(
        (_) async => [
          TestResultModel.fromEntity(passed),
          TestResultModel.fromEntity(failed),
        ],
      );

      final summary = await repository.getStatisticsSummary();

      expect(summary.totalTests, 2);
      expect(summary.passedTests, 1);
      expect(summary.failedTests, 1);
      expect(summary.averageScore, 55.0);
      expect(summary.bestScore, 70.0);
    });
  });
}

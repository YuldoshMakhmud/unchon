import '../entities/statistics_summary.dart';
import '../entities/test_result.dart';

abstract class StatisticsRepository {
  Future<List<TestResult>> getTestResults();
  Future<void> saveTestResult(TestResult result);
  Future<StatisticsSummary> getStatisticsSummary();
}

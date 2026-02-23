import '../../domain/entities/statistics_summary.dart';
import '../../domain/entities/test_result.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../datasources/statistics_local_data_source.dart';
import '../models/test_result_model.dart';

class StatisticsRepositoryImpl implements StatisticsRepository {
  final StatisticsLocalDataSource _dataSource;
  StatisticsRepositoryImpl({required StatisticsLocalDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<List<TestResult>> getTestResults() async {
    final models = await _dataSource.getTestResults();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveTestResult(TestResult result) =>
      _dataSource.saveTestResult(TestResultModel.fromEntity(result));

  @override
  Future<StatisticsSummary> getStatisticsSummary() async {
    final results = await getTestResults();
    if (results.isEmpty) return StatisticsSummary.empty;

    final passed = results.where((r) => r.passed).length;
    final scores = results.map((r) => r.percentage).toList();
    final avg = scores.reduce((a, b) => a + b) / scores.length;
    final best = scores.reduce((a, b) => a > b ? a : b);

    return StatisticsSummary(
      totalTests: results.length,
      passedTests: passed,
      failedTests: results.length - passed,
      averageScore: avg,
      bestScore: best,
    );
  }
}

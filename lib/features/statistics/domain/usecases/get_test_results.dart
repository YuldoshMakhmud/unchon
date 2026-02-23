import '../entities/test_result.dart';
import '../repositories/statistics_repository.dart';

class GetTestResults {
  final StatisticsRepository _repository;
  GetTestResults(this._repository);

  Future<List<TestResult>> call() => _repository.getTestResults();
}

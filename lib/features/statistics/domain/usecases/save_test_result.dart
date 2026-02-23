import '../entities/test_result.dart';
import '../repositories/statistics_repository.dart';

class SaveTestResult {
  final StatisticsRepository _repository;
  SaveTestResult(this._repository);

  Future<void> call(TestResult result) => _repository.saveTestResult(result);
}

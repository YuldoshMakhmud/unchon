import '../entities/statistics_summary.dart';
import '../repositories/statistics_repository.dart';

class GetStatisticsSummary {
  final StatisticsRepository _repository;
  GetStatisticsSummary(this._repository);

  Future<StatisticsSummary> call() => _repository.getStatisticsSummary();
}

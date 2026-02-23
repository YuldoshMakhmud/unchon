import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/statistics_local_data_source.dart';
import '../../data/repositories/statistics_repository_impl.dart';
import '../../domain/entities/statistics_summary.dart';
import '../../domain/entities/test_result.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/usecases/get_statistics_summary.dart';
import '../../domain/usecases/get_test_results.dart';

// --- Data source ---
final statisticsLocalDataSourceProvider = Provider<StatisticsLocalDataSource>(
  (ref) => StatisticsLocalDataSourceImpl(),
);

// --- Repository ---
final statisticsRepositoryProvider = Provider<StatisticsRepository>(
  (ref) => StatisticsRepositoryImpl(
    dataSource: ref.watch(statisticsLocalDataSourceProvider),
  ),
);

// --- Providers ---
final testResultsProvider = FutureProvider<List<TestResult>>(
  (ref) => GetTestResults(ref.watch(statisticsRepositoryProvider)).call(),
);

final statisticsSummaryProvider = FutureProvider<StatisticsSummary>(
  (ref) =>
      GetStatisticsSummary(ref.watch(statisticsRepositoryProvider)).call(),
);

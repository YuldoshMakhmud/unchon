class StatisticsSummary {
  final int totalTests;
  final int passedTests;
  final int failedTests;
  final double averageScore;
  final double bestScore;

  const StatisticsSummary({
    required this.totalTests,
    required this.passedTests,
    required this.failedTests,
    required this.averageScore,
    required this.bestScore,
  });

  static const StatisticsSummary empty = StatisticsSummary(
    totalTests: 0,
    passedTests: 0,
    failedTests: 0,
    averageScore: 0.0,
    bestScore: 0.0,
  );
}

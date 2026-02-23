import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/language/domain/entities/app_language.dart';
import '../features/statistics/domain/entities/test_result.dart';
import '../features/statistics/domain/entities/statistics_summary.dart';
import '../features/statistics/presentation/providers/statistics_providers.dart';

class StatisticsScreen extends ConsumerWidget {
  final AppLanguage language;

  const StatisticsScreen({super.key, required this.language});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(testResultsProvider);
    final summaryAsync = ref.watch(statisticsSummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_getLocalizedText('통계', 'Statistika', 'Статистика', 'Thống kê')),
        backgroundColor: const Color(0xFF0047A0),
        foregroundColor: Colors.white,
      ),
      body: resultsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Xatolik: $e')),
        data: (results) {
          final summary = summaryAsync.valueOrNull ?? StatisticsSummary.empty;
          final reversedResults = results.reversed.toList();
          return reversedResults.isEmpty
              ? _buildEmptyState()
              : _buildContent(reversedResults, summary);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            _getLocalizedText(
              '아직 시험 기록이 없습니다',
              'Hali test natijalari yo\'q',
              'Пока нет результатов тестов',
              'Chưa có kết quả thi',
            ),
            style: TextStyle(fontSize: 18, color: Colors.grey[500]),
          ),
          const SizedBox(height: 8),
          Text(
            _getLocalizedText(
              '시험을 보면 여기에 표시됩니다',
              'Test topshirsangiz, natijalar shu yerda ko\'rinadi',
              'Результаты появятся после прохождения теста',
              'Kết quả sẽ hiện ở đây sau khi thi',
            ),
            style: TextStyle(fontSize: 14, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<TestResult> results, StatisticsSummary summary) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary cards
          _buildSummaryCards(summary),

          const SizedBox(height: 24),

          // Performance chart-like display
          _buildPerformanceCard(results),

          const SizedBox(height: 24),

          // Test history
          Text(
            _getLocalizedText('시험 기록', 'Test tarixi', 'История тестов', 'Lịch sử thi'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          ...results.asMap().entries.map((entry) {
            return _buildResultCard(entry.value, results.length - entry.key);
          }),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(StatisticsSummary summary) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                icon: Icons.assignment,
                label: _getLocalizedText('총 시험', 'Jami testlar', 'Всего тестов', 'Tổng bài thi'),
                value: '${summary.totalTests}',
                color: const Color(0xFF0047A0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoCard(
                icon: Icons.check_circle,
                label: _getLocalizedText('합격', 'O\'tgan', 'Сдано', 'Đậu'),
                value: '${summary.passedTests}',
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                icon: Icons.trending_up,
                label: _getLocalizedText('평균 점수', 'O\'rtacha ball', 'Средний балл', 'Điểm TB'),
                value: '${summary.averageScore.toStringAsFixed(1)}%',
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoCard(
                icon: Icons.emoji_events,
                label: _getLocalizedText('최고 점수', 'Eng yuqori ball', 'Лучший балл', 'Điểm cao nhất'),
                value: '${summary.bestScore.toStringAsFixed(1)}%',
                color: Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceCard(List<TestResult> results) {
    if (results.isEmpty) return const SizedBox();

    // Show last 10 results as a visual bar chart
    final recentResults = results.take(10).toList().reversed.toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getLocalizedText(
              '최근 성적 추이',
              'So\'nggi natijalar',
              'Последние результаты',
              'Kết quả gần đây',
            ),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: recentResults.map((result) {
                final barHeight = (result.percentage / 100) * 100;
                final isPassed = result.percentage >= 60;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          result.percentage.toStringAsFixed(0),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isPassed ? Colors.green : Colors.red,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: barHeight.clamp(8.0, 100.0),
                          decoration: BoxDecoration(
                            color: isPassed ? Colors.green.shade400 : Colors.red.shade400,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          // Pass line indicator
          Row(
            children: [
              Container(
                width: 12,
                height: 2,
                color: Colors.orange,
              ),
              const SizedBox(width: 4),
              Text(
                _getLocalizedText('합격선 60%', 'O\'tish 60%', 'Проходной 60%', 'Đậu 60%'),
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(TestResult result, int index) {
    final isPassed = result.passed;
    final date = result.completedAt;
    final dateStr =
        '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPassed ? Colors.green.shade200 : Colors.red.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isPassed ? Colors.green.shade50 : Colors.red.shade50,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '#$index',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isPassed ? Colors.green.shade700 : Colors.red.shade700,
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              '${result.correctAnswers}/${result.totalQuestions}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isPassed ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${result.percentage.toStringAsFixed(1)}%',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              isPassed ? Icons.check_circle : Icons.cancel,
              size: 18,
              color: isPassed ? Colors.green : Colors.red,
            ),
          ],
        ),
        subtitle: Text(
          dateStr,
          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
        ),
        trailing: Text(
          isPassed
              ? _getLocalizedText('합격', 'O\'tdi', 'Сдал', 'Đậu')
              : _getLocalizedText('불합격', 'O\'tmadi', 'Не сдал', 'Rớt'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isPassed ? Colors.green.shade700 : Colors.red.shade700,
          ),
        ),
      ),
    );
  }

  String _getLocalizedText(String ko, String uz, String ru, String vi) {
    switch (language) {
      case AppLanguage.korean:
        return ko;
      case AppLanguage.uzbek:
        return uz;
      case AppLanguage.russian:
        return ru;
      case AppLanguage.vietnamese:
        return vi;
    }
  }
}

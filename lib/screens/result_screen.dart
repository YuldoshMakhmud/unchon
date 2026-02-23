import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/language/domain/entities/app_language.dart';
import '../routing/app_router.dart';

class ResultScreen extends StatelessWidget {
  final AppLanguage language;
  final int total;
  final int correct;

  const ResultScreen({
    super.key,
    required this.language,
    required this.total,
    required this.correct,
  });

  @override
  Widget build(BuildContext context) {
    final double percent = (correct / total) * 100;
    final bool passed = percent >= 60;
    final int wrong = total - correct;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: passed
                ? [const Color(0xFF0047A0), const Color(0xFF0066CC)]
                : [Colors.red.shade700, Colors.red.shade400],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),

              // Result icon
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  passed ? Icons.emoji_events : Icons.refresh,
                  size: 80,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              // Result text
              Text(
                passed
                    ? _getLocalizedText('합격!', 'O\'tdingiz!', 'Сдали!', 'Đậu!')
                    : _getLocalizedText('불합격', 'O\'tmadingiz', 'Не сдали', 'Rớt'),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '${percent.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),

              const SizedBox(height: 32),

              // Stats cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatCard(
                      icon: Icons.quiz,
                      value: '$total',
                      label: _getLocalizedText('총 문제', 'Jami', 'Всего', 'Tổng'),
                      color: Colors.white,
                    ),
                    _buildStatCard(
                      icon: Icons.check_circle,
                      value: '$correct',
                      label: _getLocalizedText('정답', 'To\'g\'ri', 'Верно', 'Đúng'),
                      color: Colors.greenAccent,
                    ),
                    _buildStatCard(
                      icon: Icons.cancel,
                      value: '$wrong',
                      label: _getLocalizedText('오답', 'Noto\'g\'ri', 'Неверно', 'Sai'),
                      color: Colors.redAccent,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Pass threshold info
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getLocalizedText(
                    '합격 기준: 60% 이상',
                    'O\'tish ball: 60% va yuqori',
                    'Проходной балл: 60% и выше',
                    'Điểm đậu: 60% trở lên',
                  ),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
                ),
              ),

              const Spacer(),

              // Back button
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.go(AppRoutes.home),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: passed ? const Color(0xFF0047A0) : Colors.red.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _getLocalizedText(
                        '홈으로 돌아가기',
                        'Bosh sahifaga qaytish',
                        'Вернуться на главную',
                        'Quay lại trang chủ',
                      ),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/language/domain/entities/app_language.dart';
import '../features/statistics/domain/entities/statistics_summary.dart';
import '../features/statistics/presentation/providers/statistics_providers.dart';
import '../routing/app_router.dart';

class ProfileScreen extends ConsumerWidget {
  final AppLanguage language;

  const ProfileScreen({super.key, required this.language});

  // ==================== LOCALIZATION ====================
  String _t(String ko, String uz, String ru, String vi) {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateStreamProvider);
    final summaryAsync = ref.watch(statisticsSummaryProvider);

    final user = authState.valueOrNull;
    final isLoggedIn = user != null;
    final isAdmin = user?.isAdmin ?? false;
    final summary = summaryAsync.valueOrNull ?? StatisticsSummary.empty;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          // ===== APP BAR =====
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFF0047A0),
            foregroundColor: Colors.white,
            title: Text(
              _t('프로필', 'Profil', 'Профиль', 'Hồ sơ'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildProfileHeader(isLoggedIn, isAdmin, user?.email),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ===== STATISTICS SUMMARY CARD =====
                  if (isLoggedIn || summary.totalTests > 0) ...[
                    _buildStatsSummaryCard(context, summary),
                    const SizedBox(height: 16),
                  ],

                  // ===== MENU SECTIONS =====
                  _buildMenuSection(
                    title: _t(
                      '내 정보',
                      'Mening ma\'lumotlarim',
                      'Мои данные',
                      'Thông tin của tôi',
                    ),
                    items: [
                      _MenuItem(
                        icon: Icons.analytics_outlined,
                        iconColor: const Color(0xFF8B5CF6),
                        title: _t(
                          '시험 결과',
                          'Test natijalari',
                          'Результаты тестов',
                          'Kết quả thi',
                        ),
                        subtitle: _t(
                          'Barcha natijalarni ko\'rish',
                          'Barcha natijalarni ko\'rish',
                          'Посмотреть все результаты',
                          'Xem tất cả kết quả',
                        ),
                        onTap: () =>
                            context.push(AppRoutes.statistics, extra: language),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  _buildMenuSection(
                    title: _t('정보', 'Ma\'lumot', 'Информация', 'Thông tin'),
                    items: [
                      _MenuItem(
                        icon: Icons.privacy_tip_outlined,
                        iconColor: const Color(0xFF0047A0),
                        title: _t(
                          '개인정보 처리방침',
                          'Maxfiylik siyosati',
                          'Политика конфиденциальности',
                          'Chính sách bảo mật',
                        ),
                        subtitle: _t(
                          'Ma\'lumotlar xavfsizligi',
                          'Ma\'lumotlar xavfsizligi',
                          'Защита данных',
                          'Bảo vệ dữ liệu',
                        ),
                        onTap: () => _openPrivacyPolicy(context),
                      ),
                      _MenuItem(
                        icon: Icons.support_agent_outlined,
                        iconColor: const Color(0xFF10B981),
                        title: _t(
                          '고객 지원',
                          'Qo\'llab-quvvatlash',
                          'Поддержка',
                          'Hỗ trợ',
                        ),
                        subtitle: _t(
                          'yuldoshmakhmud@gmail.com',
                          'yuldoshmakhmud@gmail.com',
                          'yuldoshmakhmud@gmail.com',
                          'yuldoshmakhmud@gmail.com',
                        ),
                        onTap: () => _openSupport(context),
                      ),
                      _MenuItem(
                        icon: Icons.info_outline,
                        iconColor: const Color(0xFFF59E0B),
                        title: _t(
                          '앱 버전',
                          'Versiya',
                          'Версия приложения',
                          'Phiên bản',
                        ),
                        subtitle: 'Unchon v1.0.0',
                        onTap: null,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF0047A0,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'v1.0.0',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0047A0),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ===== AUTH SECTION =====
                  _buildMenuSection(
                    title: _t('계정', 'Akkount', 'Аккаунт', 'Tài khoản'),
                    items: isLoggedIn
                        ? [
                            _MenuItem(
                              icon: Icons.logout,
                              iconColor: Colors.red,
                              title: _t(
                                '로그아웃',
                                'Chiqish',
                                'Выход',
                                'Đăng xuất',
                              ),
                              subtitle: _t(
                                'Akkauntdan chiqish',
                                'Akkauntdan chiqish',
                                'Выйти из аккаунта',
                                'Thoát tài khoản',
                              ),
                              onTap: () => _confirmSignOut(context, ref),
                              titleColor: Colors.red,
                            ),
                          ]
                        : [
                            _MenuItem(
                              icon: Icons.login,
                              iconColor: const Color(0xFF0047A0),
                              title: _t('로그인', 'Kirish', 'Войти', 'Đăng nhập'),
                              subtitle: _t(
                                'Akkauntga kirish',
                                'Akkauntga kirish',
                                'Войти в аккаунт',
                                'Đăng nhập tài khoản',
                              ),
                              onTap: () => context.push(AppRoutes.login),
                            ),
                            _MenuItem(
                              icon: Icons.person_add_outlined,
                              iconColor: const Color(0xFF10B981),
                              title: _t(
                                '회원가입',
                                'Ro\'yxatdan o\'tish',
                                'Регистрация',
                                'Đăng ký',
                              ),
                              subtitle: _t(
                                'Yangi akkount yaratish',
                                'Yangi akkount yaratish',
                                'Создать новый аккаунт',
                                'Tạo tài khoản mới',
                              ),
                              onTap: () => context.push(AppRoutes.register),
                            ),
                          ],
                  ),

                  const SizedBox(height: 32),

                  // ===== FOOTER =====
                  Text(
                    '© 2025 Unchon App. All rights reserved.',
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _t(
                      '한국 운전면허 시험 준비 앱',
                      'Koreya haydovchilik imtihoniga tayyorlanish',
                      'Подготовка к корейским водительским правам',
                      'Chuẩn bị thi bằng lái xe Hàn Quốc',
                    ),
                    style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== PROFILE HEADER ====================
  Widget _buildProfileHeader(bool isLoggedIn, bool isAdmin, String? email) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0047A0), Color(0xFF0066CC)],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            // Avatar
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white38, width: 2),
              ),
              child: Center(
                child: Text(
                  isLoggedIn
                      ? (email?.isNotEmpty == true
                            ? email![0].toUpperCase()
                            : '👤')
                      : '👤',
                  style: TextStyle(
                    fontSize: isLoggedIn ? 36 : 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (isLoggedIn) ...[
              Text(
                email ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              if (isAdmin)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'ADMIN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '🚗 Haydovchi',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
            ] else ...[
              const Text(
                'Mehmon',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Kirish yoki ro\'yxatdan o\'ting',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==================== STATS SUMMARY CARD ====================
  Widget _buildStatsSummaryCard(
    BuildContext context,
    StatisticsSummary summary,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                color: Color(0xFF0047A0),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                _t(
                  '내 성적 요약',
                  'Natijalar xulosasi',
                  'Сводка результатов',
                  'Tóm tắt kết quả',
                ),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () =>
                    context.push(AppRoutes.statistics, extra: language),
                child: const Text(
                  'Ko\'proq →',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF0047A0),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildStatChip(
                '${summary.totalTests}',
                _t('Jami', 'Jami', 'Всего', 'Tổng'),
                const Color(0xFF0047A0),
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                '${summary.passedTests}',
                _t('O\'tdi', 'O\'tdi', 'Сдал', 'Đậu'),
                Colors.green,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                '${summary.averageScore.toStringAsFixed(0)}%',
                _t('O\'rtacha', 'O\'rtacha', 'Среднее', 'TB'),
                Colors.orange,
              ),
              const SizedBox(width: 8),
              _buildStatChip(
                '${summary.bestScore.toStringAsFixed(0)}%',
                _t('Eng yaxshi', 'Eng yaxshi', 'Лучшее', 'Tốt nhất'),
                Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ==================== MENU SECTION ====================
  Widget _buildMenuSection({
    required String title,
    required List<_MenuItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey[500],
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == items.length - 1;
              return _buildMenuTile(item, isLast);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuTile(_MenuItem item, bool isLast) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: isLast ? const Radius.circular(16) : Radius.zero,
              bottomRight: isLast ? const Radius.circular(16) : Radius.zero,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: item.iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item.icon, color: item.iconColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: item.titleColor ?? const Color(0xFF1A1A2E),
                          ),
                        ),
                        if (item.subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  item.trailing ??
                      (item.onTap != null
                          ? Icon(
                              Icons.chevron_right,
                              color: Colors.grey[400],
                              size: 20,
                            )
                          : const SizedBox()),
                ],
              ),
            ),
          ),
        ),
        if (!isLast) Divider(height: 1, indent: 68, color: Colors.grey[100]),
      ],
    );
  }

  // ==================== ACTIONS ====================
  Future<void> _openPrivacyPolicy(BuildContext context) async {
    // Privacy policy URL — real loyihada o'z URL ingizni qo'ying
    const url = 'https://sites.google.com/view/unchon/home';
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          _showInfoDialog(
            context,
            _t(
              '개인정보 처리방침',
              'Maxfiylik siyosati',
              'Конфиденциальность',
              'Chính sách',
            ),
            _t(
              '이 앱은 개인 데이터를 수집하지 않습니다. 시험 결과는 기기에만 저장됩니다.',
              'Bu ilova shaxsiy ma\'lumotlarni to\'plamaydi. Test natijalari faqat qurilmangizda saqlanadi.',
              'Это приложение не собирает личные данные. Результаты тестов хранятся только на устройстве.',
              'Ứng dụng này không thu thập dữ liệu cá nhân. Kết quả chỉ lưu trên thiết bị.',
            ),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        _showInfoDialog(
          context,
          _t(
            '개인정보 처리방침',
            'Maxfiylik siyosati',
            'Конфиденциальность',
            'Chính sách',
          ),
          _t(
            '이 앱은 개인 데이터를 수집하지 않습니다. 시험 결과는 기기에만 저장됩니다.',
            'Bu ilova shaxsiy ma\'lumotlarni to\'plamaydi. Test natijalari faqat qurilmangizda saqlanadi.',
            'Это приложение не собирает личные данные. Результаты тестов хранятся только на устройстве.',
            'Ứng dụng này không thu thập dữ liệu cá nhân. Kết quả chỉ lưu trên thiết bị.',
          ),
        );
      }
    }
  }

  Future<void> _openSupport(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'yuldoshmakhmud@gmail.com',
      queryParameters: {
        'subject': 'Unchon App - Yordam so\'rovi',
        'body': 'Qurilma: Android\nVersiya: 1.0.0\n\nSavol/Muammo:\n',
      },
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (context.mounted) {
          _showInfoDialog(
            context,
            _t('고객 지원', 'Qo\'llab-quvvatlash', 'Поддержка', 'Hỗ trợ'),
            _t(
              '이메일: yuldoshmakhmud@gmail.com',
              'Email: yuldoshmakhmud@gmail.com',
              'Email: yuldoshmakhmud@gmail.com',
              'Email: yuldoshmakhmud@gmail.com',
            ),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        _showInfoDialog(
          context,
          _t('고객 지원', 'Qo\'llab-quvvatlash', 'Поддержка', 'Hỗ trợ'),
          'Email: yuldoshmakhmud@gmail.com',
        );
      }
    }
  }

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(message, style: const TextStyle(height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              _t('확인', 'OK', 'OK', 'OK'),
              style: const TextStyle(
                color: Color(0xFF0047A0),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _t('로그아웃', 'Chiqish', 'Выход', 'Đăng xuất'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          _t(
            '정말 로그아웃하시겠습니까?',
            'Akkauntdan chiqishni xohlaysizmi?',
            'Вы уверены, что хотите выйти?',
            'Bạn có chắc muốn đăng xuất không?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              _t('취소', 'Bekor', 'Отмена', 'Hủy'),
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(_t('로그아웃', 'Chiqish', 'Выйти', 'Đăng xuất')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
      if (context.mounted) {
        context.go(AppRoutes.home);
      }
    }
  }
}

// ==================== DATA MODEL ====================
class _MenuItem {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _MenuItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.onTap,
    this.trailing,
  });
}

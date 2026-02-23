import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/language/domain/entities/app_language.dart';
import '../features/language/presentation/providers/language_providers.dart';
import '../features/question/presentation/providers/question_providers.dart';
import '../features/home/presentation/providers/home_providers.dart';
import '../features/home/domain/entities/banner.dart';
import '../features/question/domain/entities/question.dart';
import '../routing/app_router.dart';
import '../service/firestore_uploader.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _bannerPageController = PageController();
  int _currentBannerPage = 0;
  Timer? _bannerAutoScrollTimer;

  @override
  void dispose() {
    _bannerAutoScrollTimer?.cancel();
    _bannerPageController.dispose();
    super.dispose();
  }

  void _startBannerAutoScroll(List<AppBanner> banners) {
    _bannerAutoScrollTimer?.cancel();
    if (banners.length <= 1) return;

    _bannerAutoScrollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerPageController.hasClients) return;

      final nextPage = (_currentBannerPage + 1) % banners.length;
      _bannerPageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageAsync = ref.watch(selectedLanguageProvider);
    final statsAsync = ref.watch(questionStatsProvider);
    final bannersAsync = ref.watch(activeBannersProvider);
    final authState = ref.watch(authStateStreamProvider);

    return languageAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Xatolik: $e'))),
      data: (language) {
        final stats = statsAsync.valueOrNull ?? {};
        final banners = bannersAsync.valueOrNull ?? [];
        final currentUser = authState.valueOrNull;
        final isLoggedIn = currentUser != null;
        final isAdmin = currentUser?.isAdmin ?? false;

        // Start auto-scroll when banners load
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _startBannerAutoScroll(banners);
        });

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0047A0), Color(0xFF0066CC)],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // ===== COMPACT HEADER =====
                    _buildCompactHeader(
                      language: language,
                      isLoggedIn: isLoggedIn,
                      isAdmin: isAdmin,
                      userEmail: currentUser?.email,
                      stats: stats,
                    ),

                    const SizedBox(height: 8),

                    // ===== COMPACT LANGUAGE SELECTOR =====
                    _buildCompactLanguageSelector(language),

                    const SizedBox(height: 10),

                    // ===== BANNER CAROUSEL =====
                    if (banners.isNotEmpty) ...[
                      _buildBannerCarousel(banners),
                      const SizedBox(height: 10),
                    ],

                    // ===== GRID =====
                    Expanded(child: _buildGrid(language, stats)),

                    const SizedBox(height: 10),

                    // ===== COMPACT STATS BAR =====
                    _buildCompactStats(language, stats),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ==================== COMPACT HEADER ====================

  Widget _buildCompactHeader({
    required AppLanguage language,
    required bool isLoggedIn,
    required bool isAdmin,
    required String? userEmail,
    required Map<String, int> stats,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const Text('🚗', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '한국 운전면허 시험',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (isLoggedIn)
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          userEmail ?? '',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 10),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      if (isAdmin) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.deepOrange,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const Text(
                            'ADMIN',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  )
                else
                  const Text(
                    'Korea Driver License Test',
                    style: TextStyle(fontSize: 11, color: Colors.white60),
                  ),
              ],
            ),
          ),

          // Action buttons
          if (isAdmin)
            _headerBtn(Icons.admin_panel_settings, Colors.orangeAccent, () {
              context.push(AppRoutes.adminPanel).then((_) {
                clearQuestionCache(ref);
                ref.invalidate(questionStatsProvider);
              });
            }),
          _headerBtn(
              Icons.cloud_upload_outlined, Colors.white60, _uploadToFirestore),
          _headerBtn(Icons.refresh, Colors.white60, _refreshData),
          _headerBtn(Icons.person_outline, Colors.white, () {
            context.push(AppRoutes.profile, extra: language);
          }),
        ],
      ),
    );
  }

  Widget _headerBtn(IconData icon, Color color, VoidCallback onTap) {
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        onPressed: onTap,
        icon: Icon(icon, color: color, size: 20),
      ),
    );
  }

  // ==================== COMPACT LANGUAGE SELECTOR ====================

  Widget _buildCompactLanguageSelector(AppLanguage language) {
    return GestureDetector(
      onTap: () async {
        final result = await context.push<AppLanguage>(
          AppRoutes.languageSelect,
          extra: language,
        );
        if (result != null) {
          await ref
              .read(selectedLanguageProvider.notifier)
              .setLanguage(result);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white30),
        ),
        child: Row(
          children: [
            Text(language.flag, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                language.displayName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white54, size: 14),
          ],
        ),
      ),
    );
  }

  // ==================== BANNER CAROUSEL ====================

  Widget _buildBannerCarousel(List<AppBanner> banners) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 140,
          child: PageView.builder(
            controller: _bannerPageController,
            itemCount: banners.length,
            onPageChanged: (index) {
              setState(() => _currentBannerPage = index);
            },
            itemBuilder: (context, index) {
              final banner = banners[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        banner.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: Icon(Icons.broken_image,
                                  size: 40, color: Colors.white38),
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white54,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        },
                      ),
                      if (banner.title.isNotEmpty)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding:
                                const EdgeInsets.fromLTRB(12, 20, 12, 10),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black54,
                                ],
                              ),
                            ),
                            child: Text(
                              banner.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                shadows: [
                                  Shadow(
                                      blurRadius: 4, color: Colors.black45),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (banners.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                banners.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentBannerPage == index ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _currentBannerPage == index
                        ? Colors.white
                        : Colors.white38,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ==================== GRID ====================

  Widget _buildGrid(AppLanguage language, Map<String, int> stats) {
    final items = <_GridItem>[
      _GridItem(
        icon: Icons.quiz_outlined,
        title: _getLocalizedText(
            language, '텍스트 시험', 'Matnli test', 'Текстовый тест', 'Bài thi văn bản'),
        subtitle:
            '${stats['text'] ?? 0} ${_getLocalizedText(language, '문제', 'savol', 'вопр.', 'câu')}',
        color: const Color(0xFFE11D48),
        onTap: () => _startTest(language, QuestionType.text),
      ),
      _GridItem(
        icon: Icons.image_outlined,
        title: _getLocalizedText(
            language, '이미지 문제', 'Rasmli savollar', 'Картинки', 'Hình ảnh'),
        subtitle:
            '${stats['image'] ?? 0} ${_getLocalizedText(language, '문제', 'savol', 'вопр.', 'câu')}',
        color: const Color(0xFF10B981),
        onTap: () => _startTest(language, QuestionType.image),
      ),
      _GridItem(
        icon: Icons.video_library_outlined,
        title: _getLocalizedText(
            language, '비디오 문제', 'Video savollar', 'Видео', 'Video'),
        subtitle:
            '${stats['video'] ?? 0} ${_getLocalizedText(language, '문제', 'savol', 'вопр.', 'câu')}',
        color: const Color(0xFFF59E0B),
        onTap: () => _startTest(language, QuestionType.video),
      ),
      _GridItem(
        icon: Icons.playlist_add_check,
        title: _getLocalizedText(
            language, '전체 시험', 'To\'liq test', 'Полный тест', 'Thi tổng hợp'),
        subtitle:
            '${stats['total'] ?? 0} ${_getLocalizedText(language, '문제', 'savol', 'вопр.', 'câu')}',
        color: const Color(0xFF3B82F6),
        onTap: () => _startFullTest(language),
      ),
      _GridItem(
        icon: Icons.analytics_outlined,
        title: _getLocalizedText(
            language, '통계', 'Statistika', 'Статистика', 'Thống kê'),
        subtitle: _getLocalizedText(
            language, '내 성적', 'Natijalar', 'Результаты', 'Kết quả'),
        color: const Color(0xFF8B5CF6),
        onTap: () => context.push(AppRoutes.statistics, extra: language),
      ),
      _GridItem(
        icon: Icons.menu_book_rounded,
        title: _getLocalizedText(
            language, '용어사전', 'Lug\'at', 'Словарь', 'Từ điển'),
        subtitle: _getLocalizedText(
            language, '운전 용어', 'Atamalar', 'Термины', 'Thuật ngữ'),
        color: const Color(0xFF06B6D4),
        onTap: () => context.push(AppRoutes.dictionary, extra: language),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const crossAxisCount = 2;
        const rows = 3;
        const spacing = 10.0;
        final totalHeight = constraints.maxHeight;
        final totalWidth = constraints.maxWidth;
        final cardHeight = (totalHeight - (rows - 1) * spacing) / rows;
        final cardWidth =
            (totalWidth - (crossAxisCount - 1) * spacing) / crossAxisCount;
        final aspectRatio = cardWidth / cardHeight;

        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return _buildGridCard(items[index]);
          },
        );
      },
    );
  }

  Widget _buildGridCard(_GridItem item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: item.color.withValues(alpha: 0.18),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        item.color,
                        item.color.withValues(alpha: 0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: item.color.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(item.icon, color: Colors.white, size: 22),
                ),
                const Spacer(),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== COMPACT STATS ====================

  Widget _buildCompactStats(AppLanguage language, Map<String, int> stats) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMiniStat('📝', '${stats['text'] ?? 0}',
              _getLocalizedText(language, '텍스트', 'Matn', 'Текст', 'Text')),
          _divider(),
          _buildMiniStat('🖼️', '${stats['image'] ?? 0}',
              _getLocalizedText(language, '이미지', 'Rasm', 'Картинка', 'Hình')),
          _divider(),
          _buildMiniStat('🎥', '${stats['video'] ?? 0}',
              _getLocalizedText(language, '비디오', 'Video', 'Видео', 'Video')),
          _divider(),
          _buildMiniStat('📊', '${stats['total'] ?? 0}',
              _getLocalizedText(language, '총', 'Jami', 'Всего', 'Tổng')),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String emoji, String count, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            Text(
              count,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        Text(label,
            style: const TextStyle(fontSize: 9, color: Colors.white60)),
      ],
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 28, color: Colors.white24);
  }

  // ==================== HELPERS ====================

  String _getLocalizedText(
      AppLanguage language, String ko, String uz, String ru, String vi) {
    switch (language.code) {
      case 'ko':
        return ko;
      case 'uz':
        return uz;
      case 'ru':
        return ru;
      case 'vi':
        return vi;
      default:
        return uz;
    }
  }

  void _startTest(AppLanguage language, QuestionType type) {
    context.push(AppRoutes.test,
        extra: TestScreenArgs(language: language, questionType: type));
  }

  void _startFullTest(AppLanguage language) {
    context.push(AppRoutes.test,
        extra: TestScreenArgs(language: language, isFullTest: true));
  }

  Future<void> _uploadToFirestore() async {
    final languageAsync = ref.read(selectedLanguageProvider);
    final language = languageAsync.valueOrNull;
    final existingCount = await FirestoreUploader.getFirestoreQuestionCount();

    if (!mounted) return;

    String getLT(String ko, String uz, String ru, String vi) =>
        language != null ? _getLocalizedText(language, ko, uz, ru, vi) : uz;

    final shouldUpload = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(getLT('Firestore에 업로드', 'Firestore\'ga yuklash',
            'Загрузить в Firestore', 'Tải lên Firestore')),
        content: Text(
          existingCount > 0
              ? getLT(
                  'Firestore에 $existingCount개의 문제가 있습니다. 덮어쓰시겠습니까?',
                  'Firestore\'da $existingCount ta savol bor. Qayta yuklashni xohlaysizmi?',
                  'В Firestore $existingCount вопросов. Перезаписать?',
                  'Firestore có $existingCount câu. Ghi đè?',
                )
              : getLT(
                  '로컬 문제를 Firestore에 업로드하시겠습니까?',
                  'Lokal savollarni Firestore\'ga yuklashni xohlaysizmi?',
                  'Загрузить локальные вопросы в Firestore?',
                  'Tải câu hỏi cục bộ lên Firestore?',
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(getLT('취소', 'Bekor', 'Отмена', 'Hủy')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0047A0),
              foregroundColor: Colors.white,
            ),
            child: Text(getLT('업로드', 'Yuklash', 'Загрузить', 'Tải lên')),
          ),
        ],
      ),
    );

    if (shouldUpload != true || !mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Text(getLT('업로드 중...', 'Yuklanmoqda...', 'Загрузка...', 'Đang tải...')),
          ],
        ),
      ),
    );

    try {
      final count = await FirestoreUploader.uploadQuestionsToFirestore();

      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(getLT(
            '$count개 문제가 업로드되었습니다!',
            '$count ta savol yuklandi!',
            '$count вопросов загружено!',
            '$count câu đã tải lên!',
          )),
          backgroundColor: Colors.green,
        ),
      );

      clearQuestionCache(ref);
      ref.invalidate(questionStatsProvider);
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(getLT(
            '업로드 실패: $e',
            'Yuklash xatolik: $e',
            'Ошибка загрузки: $e',
            'Lỗi tải: $e',
          )),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _refreshData() async {
    clearQuestionCache(ref);
    ref.invalidate(questionStatsProvider);
    ref.invalidate(activeBannersProvider);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ma\'lumotlar yangilandi'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
      ),
    );
  }
}

class _GridItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _GridItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}

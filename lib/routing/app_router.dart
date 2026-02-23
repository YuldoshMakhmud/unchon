import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/language/domain/entities/app_language.dart';
import '../features/question/domain/entities/question.dart';
import '../screens/splash_screen.dart';
import '../screens/home_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/test_screen.dart';
import '../screens/result_screen.dart';
import '../screens/statistics_screen.dart';
import '../screens/dictionary_screen.dart';
import '../screens/language_select_screen.dart';
import '../screens/admin/admin_panel_screen.dart';
import '../screens/admin/add_question_screen.dart';
import '../screens/admin/banner_management_screen.dart';
import '../screens/profile_screen.dart';
import '../models/question_model.dart' as old_models;

// Route path konstantlari
class AppRoutes {
  AppRoutes._();
  static const splash = '/';
  static const home = '/home';
  static const login = '/login';
  static const register = '/register';
  static const test = '/test';
  static const result = '/result';
  static const statistics = '/statistics';
  static const dictionary = '/dictionary';
  static const languageSelect = '/language-select';
  static const adminPanel = '/admin';
  static const addQuestion = '/admin/add-question';
  static const bannerManagement = '/admin/banners';
  static const profile = '/profile';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateStreamProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final isAdmin = authState.valueOrNull?.isAdmin ?? false;
      final isGoingToAdmin = state.matchedLocation.startsWith('/admin');
      if (isGoingToAdmin && !isAdmin) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => SplashScreen(
          onFinished: () {
            final authVal = ref.read(authStateStreamProvider);
            if (authVal.valueOrNull != null) {
              context.go(AppRoutes.home);
            } else {
              context.go(AppRoutes.login);
            }
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.test,
        builder: (context, state) {
          final args = state.extra as TestScreenArgs?;
          return TestScreen(
            language: args?.language ?? AppLanguage.uzbek,
            questionType: args?.questionType,
            isFullTest: args?.isFullTest ?? false,
            prefix: args?.prefix,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.result,
        builder: (context, state) {
          final args = state.extra as ResultScreenArgs;
          return ResultScreen(
            language: args.language,
            total: args.total,
            correct: args.correct,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.statistics,
        builder: (context, state) {
          final lang =
              state.extra as AppLanguage? ?? AppLanguage.uzbek;
          return StatisticsScreen(language: lang);
        },
      ),
      GoRoute(
        path: AppRoutes.dictionary,
        builder: (context, state) {
          final lang =
              state.extra as AppLanguage? ?? AppLanguage.uzbek;
          return DictionaryScreen(language: lang);
        },
      ),
      GoRoute(
        path: AppRoutes.languageSelect,
        builder: (context, state) {
          final lang =
              state.extra as AppLanguage? ?? AppLanguage.uzbek;
          return LanguageSelectScreen(currentLanguage: lang);
        },
      ),
      GoRoute(
        path: AppRoutes.adminPanel,
        builder: (context, state) => const AdminPanelScreen(),
      ),
      GoRoute(
        path: AppRoutes.addQuestion,
        builder: (context, state) {
          final editQ = state.extra as old_models.Question?;
          return AddQuestionScreen(editQuestion: editQ);
        },
      ),
      GoRoute(
        path: AppRoutes.bannerManagement,
        builder: (context, state) => const BannerManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) {
          final lang = state.extra as AppLanguage? ?? AppLanguage.uzbek;
          return ProfileScreen(language: lang);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Sahifa topilmadi: ${state.error}'),
      ),
    ),
  );
});

// Route argument sinflar
class TestScreenArgs {
  final AppLanguage language;
  final QuestionType? questionType;
  final bool isFullTest;
  final String? prefix;
  const TestScreenArgs({
    required this.language,
    this.questionType,
    this.isFullTest = false,
    this.prefix,
  });
}

class ResultScreenArgs {
  final AppLanguage language;
  final int total;
  final int correct;
  const ResultScreenArgs({
    required this.language,
    required this.total,
    required this.correct,
  });
}

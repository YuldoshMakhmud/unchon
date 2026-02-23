import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/question_model.dart';
import '../models/test_result_model.dart';

class StorageService {
  // Tanlangan tilni saqlash
  static Future<void> saveSelectedLanguage(TestLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', language.code);
  }

  // Tanlangan tilni olish
  static Future<TestLanguage> getSelectedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('selected_language') ?? 'ko';

    return TestLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => TestLanguage.korean,
    );
  }

  // Test natijalarini saqlash
  static Future<void> saveTestResult(TestResult result) async {
    final prefs = await SharedPreferences.getInstance();

    // Avvalgi natijalarni olish
    final List<String> results = prefs.getStringList('test_results') ?? [];

    // Yangi natijani qo'shish
    results.add(jsonEncode(result.toJson()));

    // Faqat oxirgi 50 ta natijani saqlash
    if (results.length > 50) {
      results.removeAt(0);
    }

    await prefs.setStringList('test_results', results);
  }

  // Barcha test natijalarini olish
  static Future<List<TestResult>> getTestResults() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> results = prefs.getStringList('test_results') ?? [];

    return results.map((json) {
      return TestResult.fromJson(jsonDecode(json));
    }).toList();
  }

  // Oxirgi test natijasini olish
  static Future<TestResult?> getLastTestResult() async {
    final results = await getTestResults();
    if (results.isEmpty) return null;
    return results.last;
  }

  // Statistikani olish
  static Future<Map<String, dynamic>> getStatistics() async {
    final results = await getTestResults();

    if (results.isEmpty) {
      return {
        'totalTests': 0,
        'passedTests': 0,
        'failedTests': 0,
        'averageScore': 0.0,
        'bestScore': 0.0,
      };
    }

    final passedTests = results.where((r) => r.passed).length;
    final failedTests = results.where((r) => !r.passed).length;
    final averageScore =
        results.map((r) => r.percentage).reduce((a, b) => a + b) /
        results.length;
    final bestScore = results
        .map((r) => r.percentage)
        .reduce((a, b) => a > b ? a : b);

    return {
      'totalTests': results.length,
      'passedTests': passedTests,
      'failedTests': failedTests,
      'averageScore': averageScore,
      'bestScore': bestScore,
    };
  }

  // Barcha ma'lumotlarni o'chirish
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Onboarding ko'rsatilganini saqlash
  static Future<void> setOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
  }

  // Onboarding ko'rsatilganmi tekshirish
  static Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_complete') ?? false;
  }
}

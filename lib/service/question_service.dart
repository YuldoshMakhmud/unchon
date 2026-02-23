import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import '../models/question_model.dart';

class QuestionService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static List<Question>? _cachedQuestions;

  /// Savollarni Firestore'dan yuklash, fallback — lokal JSON
  static Future<List<Question>> _loadAllQuestions() async {
    // Keshdan qaytarish
    if (_cachedQuestions != null && _cachedQuestions!.isNotEmpty) {
      return _cachedQuestions!;
    }

    try {
      // Firestore'dan yuklash
      final snapshot = await _firestore
          .collection('questions')
          .get(const GetOptions(source: Source.serverAndCache));

      if (snapshot.docs.isNotEmpty) {
        _cachedQuestions = snapshot.docs.map((doc) {
          final data = doc.data();
          return Question.fromJson(data);
        }).toList();

        return _cachedQuestions!;
      }
    } catch (e) {
      // Internet yo'q yoki Firestore xatolik — lokal fallback
      debugPrint('Firestore xatolik: $e');
    }

    // Fallback: lokal JSON'dan yuklash
    return _loadFromLocalJson();
  }

  /// Lokal assets/questions.json dan yuklash
  static Future<List<Question>> _loadFromLocalJson() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/questions.json',
      );

      final data = json.decode(jsonString);
      final List questionsJson = (data['questions'] as List?) ?? [];

      _cachedQuestions = questionsJson.map((q) => Question.fromJson(q)).toList();
      return _cachedQuestions!;
    } catch (e) {
      debugPrint('Lokal JSON xatolik: $e');
      return [];
    }
  }

  /// Keshni tozalash (yangilash kerak bo'lganda)
  static void clearCache() {
    _cachedQuestions = null;
  }

  /// Tur bo'yicha savollar
  static Future<List<Question>> getQuestionsByType(QuestionType type) async {
    final all = await _loadAllQuestions();
    return all.where((q) => q.type == type).toList();
  }

  /// ID prefix bo'yicha savollar (K=Korean, E=English, I=Image, V=Video)
  static Future<List<Question>> getQuestionsByPrefix(String prefix) async {
    final all = await _loadAllQuestions();
    return all.where((q) => q.id.startsWith(prefix)).toList();
  }

  /// To'liq test — 100 ta random savol
  static Future<List<Question>> getFullTest() async {
    final all = await _loadAllQuestions();
    final shuffled = List<Question>.from(all)..shuffle();
    return shuffled.take(100).toList();
  }

  /// Savollar soni statistikasi
  static Future<Map<String, int>> getStatistics() async {
    final all = await _loadAllQuestions();

    return {
      'total': all.length,
      'text': all.where((q) => q.type == QuestionType.text).length,
      'image': all.where((q) => q.type == QuestionType.image).length,
      'video': all.where((q) => q.type == QuestionType.video).length,
    };
  }
}

/// Debug uchun print
void debugPrint(String message) {
  assert(() {
    // ignore: avoid_print
    print('[QuestionService] $message');
    return true;
  }());
}

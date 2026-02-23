import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/question_model.dart';
import 'question_service.dart';

class AdminService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _questionsRef =
      _firestore.collection('questions');

  /// Barcha savollarni olish (admin uchun)
  static Future<List<Question>> getAllQuestions() async {
    final snapshot = await _questionsRef.orderBy('id').get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Question.fromJson(data);
    }).toList();
  }

  /// Yangi savol qo'shish
  static Future<void> addQuestion(Map<String, dynamic> questionData) async {
    final id = questionData['id'] as String;
    await _questionsRef.doc(id).set(questionData);
    QuestionService.clearCache();
  }

  /// Savolni yangilash
  static Future<void> updateQuestion(
      String id, Map<String, dynamic> questionData) async {
    await _questionsRef.doc(id).update(questionData);
    QuestionService.clearCache();
  }

  /// Savolni o'chirish
  static Future<void> deleteQuestion(String id) async {
    await _questionsRef.doc(id).delete();
    QuestionService.clearCache();
  }

  /// Keyingi savol ID'sini generatsiya qilish
  static Future<String> generateNextId(String type) async {
    final prefix = type == 'text'
        ? 'T'
        : type == 'image'
            ? 'I'
            : 'V';

    final snapshot = await _questionsRef.get();
    final existingIds = snapshot.docs
        .map((doc) => doc.id)
        .where((id) => id.startsWith(prefix))
        .toList();

    int maxNum = 0;
    for (final id in existingIds) {
      final numStr = id.substring(1);
      final num = int.tryParse(numStr) ?? 0;
      if (num > maxNum) maxNum = num;
    }

    return '$prefix${(maxNum + 1).toString().padLeft(3, '0')}';
  }
}

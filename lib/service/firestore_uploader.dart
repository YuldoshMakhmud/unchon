import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

/// Lokal questions.json ma'lumotlarini Firestore'ga yuklash uchun
/// Bir martalik ishlatish — ma'lumotlar yuklangandan keyin kerak emas
class FirestoreUploader {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Barcha savollarni Firestore'ga yuklash
  /// Qaytaradi: yuklangan savollar soni
  static Future<int> uploadQuestionsToFirestore({
    Function(int current, int total)? onProgress,
  }) async {
    try {
      // Lokal JSON'dan o'qish
      final String jsonString = await rootBundle.loadString(
        'assets/questions.json',
      );
      final data = json.decode(jsonString);
      final List questions = (data['questions'] as List?) ?? [];

      if (questions.isEmpty) return 0;

      int uploaded = 0;

      // Batch yozish — tezroq
      // Firestore batch limit: 500 ta document
      final batches = <WriteBatch>[];
      WriteBatch currentBatch = _firestore.batch();
      int batchCount = 0;

      for (final question in questions) {
        final String id = question['id'];
        final docRef = _firestore.collection('questions').doc(id);

        currentBatch.set(docRef, question);
        batchCount++;
        uploaded++;

        onProgress?.call(uploaded, questions.length);

        // Har 450 ta documentda yangi batch
        if (batchCount >= 450) {
          batches.add(currentBatch);
          currentBatch = _firestore.batch();
          batchCount = 0;
        }
      }

      // Oxirgi batch
      if (batchCount > 0) {
        batches.add(currentBatch);
      }

      // Barcha batch'larni yuborish
      for (final batch in batches) {
        await batch.commit();
      }

      return uploaded;
    } catch (e) {
      throw Exception('Firestore yuklash xatolik: $e');
    }
  }

  /// Firestore'dagi savollar sonini tekshirish
  static Future<int> getFirestoreQuestionCount() async {
    try {
      final snapshot = await _firestore.collection('questions').get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  /// Firestore'dagi barcha savollarni o'chirish (ehtiyot bo'ling!)
  static Future<void> clearFirestoreQuestions() async {
    final snapshot = await _firestore.collection('questions').get();
    final batch = _firestore.batch();

    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}

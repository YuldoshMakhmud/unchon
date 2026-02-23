import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/question_model.dart';

abstract class QuestionLocalDataSource {
  Future<List<QuestionModel>> loadFromAsset();
}

class QuestionLocalDataSourceImpl implements QuestionLocalDataSource {
  @override
  Future<List<QuestionModel>> loadFromAsset() async {
    final jsonString = await rootBundle.loadString('assets/questions.json');
    final data = json.decode(jsonString) as Map<String, dynamic>;
    final questionsJson = (data['questions'] as List?) ?? [];
    return questionsJson
        .map((q) => QuestionModel.fromJson(q as Map<String, dynamic>))
        .toList();
  }
}

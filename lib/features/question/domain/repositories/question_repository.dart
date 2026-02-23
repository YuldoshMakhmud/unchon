import '../entities/question.dart';

abstract class QuestionRepository {
  Future<List<Question>> getAllQuestions();
  Future<List<Question>> getQuestionsByType(QuestionType type);
  Future<List<Question>> getQuestionsByPrefix(String prefix);
  Future<List<Question>> getFullTest();
  Future<Map<String, int>> getQuestionStats();
  void clearCache();
}

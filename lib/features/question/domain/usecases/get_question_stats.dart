import '../repositories/question_repository.dart';

class GetQuestionStats {
  final QuestionRepository _repository;
  GetQuestionStats(this._repository);

  Future<Map<String, int>> call() => _repository.getQuestionStats();
}

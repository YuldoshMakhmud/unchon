import '../entities/question.dart';
import '../repositories/question_repository.dart';

class GetQuestionsByType {
  final QuestionRepository _repository;
  GetQuestionsByType(this._repository);

  Future<List<Question>> call(QuestionType type) =>
      _repository.getQuestionsByType(type);
}

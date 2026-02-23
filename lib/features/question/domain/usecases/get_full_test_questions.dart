import '../entities/question.dart';
import '../repositories/question_repository.dart';

class GetFullTestQuestions {
  final QuestionRepository _repository;
  GetFullTestQuestions(this._repository);

  Future<List<Question>> call() => _repository.getFullTest();
}

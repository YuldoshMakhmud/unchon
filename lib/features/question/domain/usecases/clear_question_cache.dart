import '../repositories/question_repository.dart';

class ClearQuestionCache {
  final QuestionRepository _repository;
  ClearQuestionCache(this._repository);

  void call() => _repository.clearCache();
}

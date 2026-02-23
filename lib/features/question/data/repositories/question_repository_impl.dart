import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/question.dart';
import '../../domain/repositories/question_repository.dart';
import '../datasources/question_local_data_source.dart';
import '../datasources/question_remote_data_source.dart';

class QuestionRepositoryImpl implements QuestionRepository {
  final QuestionRemoteDataSource _remote;
  final QuestionLocalDataSource _local;
  List<Question>? _cache;

  QuestionRepositoryImpl({
    required QuestionRemoteDataSource remoteDataSource,
    required QuestionLocalDataSource localDataSource,
  })  : _remote = remoteDataSource,
        _local = localDataSource;

  @override
  Future<List<Question>> getAllQuestions() async {
    if (_cache != null && _cache!.isNotEmpty) return _cache!;

    try {
      final models = await _remote.getQuestions();
      if (models.isNotEmpty) {
        _cache = models.map((m) => m.toEntity()).toList();
        return _cache!;
      }
    } catch (_) {
      // Fallback to local
    }

    final localModels = await _local.loadFromAsset();
    _cache = localModels.map((m) => m.toEntity()).toList();
    return _cache!;
  }

  @override
  Future<List<Question>> getQuestionsByType(QuestionType type) async {
    final all = await getAllQuestions();
    return all.where((q) => q.type == type).toList();
  }

  @override
  Future<List<Question>> getQuestionsByPrefix(String prefix) async {
    final all = await getAllQuestions();
    return all.where((q) => q.id.startsWith(prefix)).toList();
  }

  @override
  Future<List<Question>> getFullTest() async {
    final all = await getAllQuestions();
    final shuffled = List<Question>.from(all)..shuffle();
    return shuffled.take(AppStrings.fullTestCount).toList();
  }

  @override
  Future<Map<String, int>> getQuestionStats() async {
    final all = await getAllQuestions();
    return {
      'total': all.length,
      'text': all.where((q) => q.type == QuestionType.text).length,
      'image': all.where((q) => q.type == QuestionType.image).length,
      'video': all.where((q) => q.type == QuestionType.video).length,
    };
  }

  @override
  void clearCache() => _cache = null;
}

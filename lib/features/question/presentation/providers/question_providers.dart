import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/question_local_data_source.dart';
import '../../data/datasources/question_remote_data_source.dart';
import '../../data/repositories/question_repository_impl.dart';
import '../../domain/entities/question.dart';
import '../../domain/repositories/question_repository.dart';
import '../../domain/usecases/clear_question_cache.dart';
import '../../domain/usecases/get_full_test_questions.dart';
import '../../domain/usecases/get_question_stats.dart';
import '../../domain/usecases/get_questions_by_type.dart';

// --- Data sources ---
final questionRemoteDataSourceProvider = Provider<QuestionRemoteDataSource>(
  (ref) => QuestionRemoteDataSourceImpl(
    firestore: FirebaseFirestore.instance,
  ),
);

final questionLocalDataSourceProvider = Provider<QuestionLocalDataSource>(
  (ref) => QuestionLocalDataSourceImpl(),
);

// --- Repository ---
final questionRepositoryProvider = Provider<QuestionRepository>(
  (ref) => QuestionRepositoryImpl(
    remoteDataSource: ref.watch(questionRemoteDataSourceProvider),
    localDataSource: ref.watch(questionLocalDataSourceProvider),
  ),
);

// --- Stats provider ---
final questionStatsProvider = FutureProvider<Map<String, int>>(
  (ref) => GetQuestionStats(ref.watch(questionRepositoryProvider)).call(),
);

// --- Questions by type ---
final questionsByTypeProvider =
    FutureProvider.family<List<Question>, QuestionType>(
  (ref, type) =>
      GetQuestionsByType(ref.watch(questionRepositoryProvider)).call(type),
);

// --- Full test questions ---
final fullTestQuestionsProvider = FutureProvider<List<Question>>(
  (ref) => GetFullTestQuestions(ref.watch(questionRepositoryProvider)).call(),
);

// --- Clear cache action ---
void clearQuestionCache(WidgetRef ref) {
  ClearQuestionCache(ref.read(questionRepositoryProvider)).call();
  ref.invalidate(questionStatsProvider);
  ref.invalidate(questionsByTypeProvider);
  ref.invalidate(fullTestQuestionsProvider);
}

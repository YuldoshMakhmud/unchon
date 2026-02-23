import 'package:mocktail/mocktail.dart';
import 'package:unchonapp/features/auth/domain/repositories/auth_repository.dart';
import 'package:unchonapp/features/question/data/datasources/question_local_data_source.dart';
import 'package:unchonapp/features/question/data/datasources/question_remote_data_source.dart';
import 'package:unchonapp/features/question/domain/repositories/question_repository.dart';
import 'package:unchonapp/features/statistics/data/datasources/statistics_local_data_source.dart';
import 'package:unchonapp/features/statistics/domain/repositories/statistics_repository.dart';
import 'package:unchonapp/features/language/domain/repositories/language_repository.dart';

// Auth
class MockAuthRepository extends Mock implements AuthRepository {}

// Question
class MockQuestionRepository extends Mock implements QuestionRepository {}
class MockQuestionRemoteDataSource extends Mock implements QuestionRemoteDataSource {}
class MockQuestionLocalDataSource extends Mock implements QuestionLocalDataSource {}

// Statistics
class MockStatisticsRepository extends Mock implements StatisticsRepository {}
class MockStatisticsLocalDataSource extends Mock implements StatisticsLocalDataSource {}

// Language
class MockLanguageRepository extends Mock implements LanguageRepository {}

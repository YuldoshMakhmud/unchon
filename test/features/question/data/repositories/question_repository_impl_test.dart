import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:unchonapp/features/question/data/repositories/question_repository_impl.dart';
import 'package:unchonapp/features/question/domain/entities/question.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockQuestionRemoteDataSource mockRemote;
  late MockQuestionLocalDataSource mockLocal;
  late QuestionRepositoryImpl repository;

  setUp(() {
    mockRemote = MockQuestionRemoteDataSource();
    mockLocal = MockQuestionLocalDataSource();
    repository = QuestionRepositoryImpl(
      remoteDataSource: mockRemote,
      localDataSource: mockLocal,
    );
  });

  group('getAllQuestions', () {
    test('remote muvaffaqiyatli bo\'lsa remote dan qaytaradi', () async {
      when(() => mockRemote.getQuestions())
          .thenAnswer((_) async => [tQuestionModel]);

      final result = await repository.getAllQuestions();

      expect(result, isA<List<Question>>());
      expect(result.length, 1);
      verify(() => mockRemote.getQuestions()).called(1);
      verifyNever(() => mockLocal.loadFromAsset());
    });

    test('remote xato bo\'lsa localga fallback qiladi', () async {
      when(() => mockRemote.getQuestions()).thenThrow(Exception('Network error'));
      when(() => mockLocal.loadFromAsset())
          .thenAnswer((_) async => [tQuestionModel]);

      final result = await repository.getAllQuestions();

      expect(result.length, 1);
      verify(() => mockLocal.loadFromAsset()).called(1);
    });

    test('ikkinchi chaqiruvda cache ishlatadi', () async {
      when(() => mockRemote.getQuestions())
          .thenAnswer((_) async => [tQuestionModel]);

      await repository.getAllQuestions();
      await repository.getAllQuestions();

      verify(() => mockRemote.getQuestions()).called(1); // bir marta
    });

    test('clearCache dan keyin remote dan qayta yuklaydi', () async {
      when(() => mockRemote.getQuestions())
          .thenAnswer((_) async => [tQuestionModel]);

      await repository.getAllQuestions();
      repository.clearCache();
      await repository.getAllQuestions();

      verify(() => mockRemote.getQuestions()).called(2); // ikki marta
    });
  });

  group('getQuestionsByType', () {
    test('faqat text turini qaytaradi', () async {
      when(() => mockRemote.getQuestions())
          .thenAnswer((_) async => [tQuestionModel, tImageQuestionModel]);

      final result = await repository.getQuestionsByType(QuestionType.text);

      expect(result.length, 1);
      expect(result.first.type, QuestionType.text);
    });

    test('faqat image turini qaytaradi', () async {
      when(() => mockRemote.getQuestions())
          .thenAnswer((_) async => [tQuestionModel, tImageQuestionModel]);

      final result = await repository.getQuestionsByType(QuestionType.image);

      expect(result.length, 1);
      expect(result.first.type, QuestionType.image);
    });
  });

  group('getFullTest', () {
    test('maksimal 100 ta savol qaytaradi', () async {
      when(() => mockRemote.getQuestions()).thenAnswer(
        (_) async => List.generate(
          150,
          (i) => tQuestionModelWithId('T${i.toString().padLeft(3, '0')}'),
        ),
      );

      final result = await repository.getFullTest();

      expect(result.length, 100);
    });

    test('barcha savollar 100 dan kam bo\'lsa hammasini qaytaradi', () async {
      when(() => mockRemote.getQuestions())
          .thenAnswer((_) async => [tQuestionModel, tImageQuestionModel]);

      final result = await repository.getFullTest();

      expect(result.length, 2);
    });
  });

  group('getQuestionStats', () {
    test('to\'g\'ri statistika qaytaradi', () async {
      when(() => mockRemote.getQuestions())
          .thenAnswer((_) async => [tQuestionModel, tImageQuestionModel]);

      final stats = await repository.getQuestionStats();

      expect(stats['total'], 2);
      expect(stats['text'], 1);
      expect(stats['image'], 1);
      expect(stats['video'], 0);
    });
  });
}

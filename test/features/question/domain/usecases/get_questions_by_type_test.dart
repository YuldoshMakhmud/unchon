import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:unchonapp/features/question/domain/entities/question.dart';
import 'package:unchonapp/features/question/domain/usecases/get_questions_by_type.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockQuestionRepository mockRepo;
  late GetQuestionsByType usecase;

  setUp(() {
    mockRepo = MockQuestionRepository();
    usecase = GetQuestionsByType(mockRepo);
  });

  test('repositoryni to\'g\'ri tip bilan chaqiradi', () async {
    when(() => mockRepo.getQuestionsByType(QuestionType.image))
        .thenAnswer((_) async => [tQuestion]);

    final result = await usecase.call(QuestionType.image);

    expect(result, [tQuestion]);
    verify(() => mockRepo.getQuestionsByType(QuestionType.image)).called(1);
  });

  test('video tip uchun to\'g\'ri chaqiradi', () async {
    when(() => mockRepo.getQuestionsByType(QuestionType.video))
        .thenAnswer((_) async => []);

    final result = await usecase.call(QuestionType.video);

    expect(result, isEmpty);
    verify(() => mockRepo.getQuestionsByType(QuestionType.video)).called(1);
  });
}

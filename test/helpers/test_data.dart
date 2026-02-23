import 'package:unchonapp/features/question/data/models/answer_model.dart';
import 'package:unchonapp/features/question/data/models/question_model.dart';
import 'package:unchonapp/features/question/domain/entities/answer.dart';
import 'package:unchonapp/features/question/domain/entities/question.dart';
import 'package:unchonapp/features/statistics/domain/entities/question_result.dart';
import 'package:unchonapp/features/statistics/domain/entities/test_result.dart';

// --- Test question models ---
final tAnswerModel = AnswerModel(
  id: 'A',
  answerText: const {'ko': '정답A', 'uz': 'JavabA', 'ru': 'ОтветA', 'vi': 'ĐápA'},
);

final tQuestionModel = QuestionModel(
  id: 'T001',
  type: 'text',
  questionText: const {'ko': '질문', 'uz': 'Savol', 'ru': 'Вопрос', 'vi': 'Câu hỏi'},
  answers: [
    tAnswerModel,
    AnswerModel(id: 'B', answerText: const {'ko': '오답B', 'uz': 'JavabB', 'ru': 'ОтветB', 'vi': 'ĐápB'}),
  ],
  correctAnswerId: 'A',
  explanation: const {'ko': '설명', 'uz': 'Izoh', 'ru': 'Объяснение', 'vi': 'Giải thích'},
  category: 'test',
);

final tImageQuestionModel = QuestionModel(
  id: 'I001',
  type: 'image',
  questionText: const {'ko': '이미지 질문', 'uz': 'Rasm savol', 'ru': 'Вопрос с картинкой', 'vi': 'Câu hỏi hình'},
  answers: [tAnswerModel],
  correctAnswerId: 'A',
  explanation: const {'ko': '설명', 'uz': 'Izoh', 'ru': 'Объяснение', 'vi': 'Giải thích'},
  category: 'test',
  imageUrl: 'https://example.com/image.jpg',
);

// --- Domain entities ---
final tAnswer = Answer(
  id: 'A',
  answerText: const {'ko': '정답A', 'uz': 'JavabA', 'ru': 'ОтветA', 'vi': 'ĐápA'},
);

final tQuestion = Question(
  id: 'T001',
  type: QuestionType.text,
  questionText: const {'ko': '질문', 'uz': 'Savol', 'ru': 'Вопрос', 'vi': 'Câu hỏi'},
  answers: [tAnswer],
  correctAnswerId: 'A',
  explanation: const {'ko': '설명', 'uz': 'Izoh', 'ru': 'Объяснение', 'vi': 'Giải thích'},
  category: 'test',
);

final tQuestion2 = Question(
  id: 'T002',
  type: QuestionType.text,
  questionText: const {'ko': '질문2', 'uz': 'Savol2', 'ru': 'Вопрос2', 'vi': 'Câu hỏi2'},
  answers: [tAnswer],
  correctAnswerId: 'A',
  explanation: const {'ko': '설명2', 'uz': 'Izoh2', 'ru': 'Объяснение2', 'vi': 'Giải thích2'},
  category: 'test',
);

// --- Test results ---
final tTestResult = TestResult(
  totalQuestions: 10,
  correctAnswers: 7,
  wrongAnswers: 3,
  percentage: 70.0,
  passed: true,
  completedAt: DateTime(2024, 1, 1),
  languageCode: 'uz',
  questionResults: [
    QuestionResult(
      questionId: 'T001',
      userAnswerId: 'A',
      correctAnswerId: 'A',
      isCorrect: true,
    ),
  ],
);

QuestionModel tQuestionModelWithId(String id) => QuestionModel(
      id: id,
      type: 'text',
      questionText: const {'ko': '질문'},
      answers: [tAnswerModel],
      correctAnswerId: 'A',
      explanation: const {'ko': '설명'},
      category: 'test',
    );

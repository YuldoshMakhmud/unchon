import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../features/language/domain/entities/app_language.dart';
import '../features/question/domain/entities/question.dart';
import '../features/question/domain/entities/answer.dart';
import '../features/test_session/presentation/providers/test_session_providers.dart';
import '../features/question/presentation/providers/question_providers.dart';
import '../core/utils/youtube_id_extractor.dart';
import '../routing/app_router.dart';

class TestScreen extends ConsumerStatefulWidget {
  final AppLanguage language;
  final QuestionType? questionType;
  final bool isFullTest;
  final String? prefix;

  const TestScreen({
    super.key,
    required this.language,
    required this.questionType,
    this.isFullTest = false,
    this.prefix,
  });

  @override
  ConsumerState<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends ConsumerState<TestScreen> {
  bool _isLoading = true;
  YoutubePlayerController? _youtubeController;
  String? _currentVideoId;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  @override
  void dispose() {
    _youtubeController?.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    List<Question> questions;

    try {
      if (widget.isFullTest) {
        questions =
            await ref.read(fullTestQuestionsProvider.future);
      } else if (widget.questionType != null) {
        questions = await ref
            .read(questionsByTypeProvider(widget.questionType!).future);
      } else {
        questions = await ref.read(fullTestQuestionsProvider.future);
      }

      if (!mounted) return;

      ref
          .read(testSessionProvider.notifier)
          .startSession(questions);

      setState(() => _isLoading = false);

      // Setup video controller for first question
      if (questions.isNotEmpty &&
          questions[0].type == QuestionType.video) {
        _setupVideoController(questions[0]);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _setupVideoController(Question question) {
    if (question.type == QuestionType.video && question.videoUrl != null) {
      final videoId = YoutubeIdExtractor.extract(question.videoUrl);
      if (videoId != null && videoId != _currentVideoId) {
        _currentVideoId = videoId;
        if (_youtubeController == null) {
          _youtubeController = YoutubePlayerController(
            initialVideoId: videoId,
            flags: const YoutubePlayerFlags(
              autoPlay: false,
              mute: false,
              enableCaption: false,
            ),
          );
        } else {
          _youtubeController!.load(videoId);
          _youtubeController!.pause();
        }
      }
    } else {
      _youtubeController?.dispose();
      _youtubeController = null;
      _currentVideoId = null;
    }
  }

  void _onSelectAnswer(String answerId) {
    ref.read(testSessionProvider.notifier).selectAnswer(answerId);
  }

  Future<void> _onNextQuestion() async {
    final session = ref.read(testSessionProvider);
    if (session == null) return;

    if (session.isLastQuestion || session.isFinished) {
      // Save result and navigate
      await ref
          .read(testSessionProvider.notifier)
          .saveResult(widget.language.code);

      if (!mounted) return;

      final finishedSession = ref.read(testSessionProvider);
      if (finishedSession == null) return;

      context.pushReplacement(
        AppRoutes.result,
        extra: ResultScreenArgs(
          language: widget.language,
          total: finishedSession.questions.length,
          correct: finishedSession.correctCount,
        ),
      );

      ref.read(testSessionProvider.notifier).reset();
    } else {
      final currentSession = ref.read(testSessionProvider);
      final nextIndex = (currentSession?.currentIndex ?? 0) + 1;
      ref.read(testSessionProvider.notifier).nextQuestion();

      final updatedSession = ref.read(testSessionProvider);
      if (updatedSession != null &&
          nextIndex < updatedSession.questions.length) {
        _setupVideoController(updatedSession.questions[nextIndex]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final session = ref.watch(testSessionProvider);

    if (session == null || session.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Test")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.info_outline, size: 60, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                _getLocalizedText(
                  '이 유형의 문제가 없습니다',
                  'Bu turdagi savollar mavjud emas',
                  'Нет вопросов данного типа',
                  'Không có câu hỏi loại này',
                ),
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: Text(_getLocalizedText('돌아가기', 'Orqaga', 'Назад', 'Quay lại')),
              ),
            ],
          ),
        ),
      );
    }

    final question = session.currentQuestion;
    final selectedLang = widget.language.code;
    final koreanQuestion = question.getQuestionText('ko');
    final translatedQuestion = question.getQuestionText(selectedLang);
    final progress = (session.currentIndex + 1) / session.questions.length;

    // Setup video if needed
    if (question.type == QuestionType.video) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _setupVideoController(question);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("${session.currentIndex + 1} / ${session.questions.length}"),
        backgroundColor: const Color(0xFF0047A0),
        foregroundColor: Colors.white,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle,
                    color: Colors.greenAccent, size: 18),
                const SizedBox(width: 4),
                Text('${session.correctCount}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            valueColor:
                const AlwaysStoppedAnimation<Color>(Color(0xFF0047A0)),
            minHeight: 4,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question type badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTypeColor(question.type)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getTypeLabel(question.type),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _getTypeColor(question.type),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Question text
                  Text(
                    koreanQuestion,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  if (selectedLang != 'ko')
                    Text(
                      translatedQuestion,
                      style:
                          TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),

                  const SizedBox(height: 16),

                  // Image
                  if (question.type == QuestionType.image &&
                      question.imageUrl != null &&
                      question.imageUrl!.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          question.imageUrl!,
                          fit: BoxFit.contain,
                          height: 200,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 200,
                              color: Colors.grey[200],
                              child: const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.broken_image,
                                        size: 50, color: Colors.grey),
                                    SizedBox(height: 8),
                                    Text('Image not available',
                                        style:
                                            TextStyle(color: Colors.grey)),
                                  ],
                                ),
                              ),
                            );
                          },
                          loadingBuilder:
                              (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 200,
                              color: Colors.grey[100],
                              child: Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress
                                              .cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                  // YouTube Video Player
                  if (question.type == QuestionType.video &&
                      _youtubeController != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.orange.shade300),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: YoutubePlayer(
                          controller: _youtubeController!,
                          showVideoProgressIndicator: true,
                          progressIndicatorColor: const Color(0xFF0047A0),
                        ),
                      ),
                    )
                  else if (question.type == QuestionType.video &&
                      question.videoUrl != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.videocam,
                              color: Colors.orange.shade700),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _getLocalizedText(
                                '비디오를 로드할 수 없습니다',
                                'Videoni yuklab bo\'lmadi',
                                'Не удалось загрузить видео',
                                'Không thể tải video',
                              ),
                              style: TextStyle(
                                  color: Colors.orange.shade700,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Answer buttons
                  ...question.answers.map((answer) {
                    return _buildAnswerOption(
                      answer: answer,
                      question: question,
                      selectedAnswerId: session.selectedAnswerId,
                      selectedLang: selectedLang,
                    );
                  }),

                  // Explanation
                  if (session.showExplanation) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:
                            session.selectedAnswerId == question.correctAnswerId
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              session.selectedAnswerId == question.correctAnswerId
                                  ? Colors.green.shade300
                                  : Colors.red.shade300,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                session.selectedAnswerId ==
                                        question.correctAnswerId
                                    ? Icons.celebration
                                    : Icons.info_outline,
                                color: session.selectedAnswerId ==
                                        question.correctAnswerId
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                session.selectedAnswerId ==
                                        question.correctAnswerId
                                    ? _getLocalizedText('정답!', 'To\'g\'ri!',
                                        'Правильно!', 'Đúng!')
                                    : _getLocalizedText('오답!', 'Noto\'g\'ri!',
                                        'Неправильно!', 'Sai!'),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: session.selectedAnswerId ==
                                          question.correctAnswerId
                                      ? Colors.green.shade700
                                      : Colors.red.shade700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            question.getExplanation('ko'),
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          if (selectedLang != 'ko') ...[
                            const SizedBox(height: 4),
                            Text(
                              question.getExplanation(selectedLang),
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey[700]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // Next button
          if (session.showExplanation)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _onNextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0047A0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  session.isLastQuestion
                      ? _getLocalizedText('결과 보기', 'Natijani ko\'rish',
                          'Посмотреть результат', 'Xem kết quả')
                      : _getLocalizedText('다음 문제', 'Keyingi savol',
                          'Следующий вопрос', 'Câu tiếp theo'),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAnswerOption({
    required Answer answer,
    required Question question,
    required String? selectedAnswerId,
    required String selectedLang,
  }) {
    final koreanAnswer = answer.getText('ko');
    final translatedAnswer = answer.getText(selectedLang);
    final isSelected = selectedAnswerId == answer.id;
    final isCorrectAnswer = answer.id == question.correctAnswerId;
    final showResult = selectedAnswerId != null;

    Color bgColor = Colors.white;
    Color borderColor = Colors.grey.shade300;
    Color textColor = Colors.black87;
    IconData? trailingIcon;

    if (showResult) {
      if (isCorrectAnswer) {
        bgColor = Colors.green.shade50;
        borderColor = Colors.green;
        textColor = Colors.green.shade800;
        trailingIcon = Icons.check_circle;
      } else if (isSelected && !isCorrectAnswer) {
        bgColor = Colors.red.shade50;
        borderColor = Colors.red;
        textColor = Colors.red.shade800;
        trailingIcon = Icons.cancel;
      } else {
        bgColor = Colors.grey.shade50;
        borderColor = Colors.grey.shade200;
        textColor = Colors.grey;
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: showResult ? null : () => _onSelectAnswer(answer.id),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: borderColor,
                  width:
                      showResult && (isSelected || isCorrectAnswer) ? 2 : 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: showResult
                        ? (isCorrectAnswer
                            ? Colors.green
                            : (isSelected ? Colors.red : Colors.grey.shade300))
                        : const Color(0xFF0047A0).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      answer.id,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: showResult
                            ? (isCorrectAnswer || isSelected
                                ? Colors.white
                                : Colors.grey)
                            : const Color(0xFF0047A0),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        koreanAnswer,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: textColor),
                      ),
                      if (selectedLang != 'ko')
                        Text(
                          translatedAnswer,
                          style: TextStyle(
                              color: textColor.withValues(alpha: 0.7),
                              fontSize: 13),
                        ),
                    ],
                  ),
                ),
                if (trailingIcon != null)
                  Icon(trailingIcon,
                      color: isCorrectAnswer ? Colors.green : Colors.red),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(QuestionType type) {
    switch (type) {
      case QuestionType.text:
        return Colors.blue;
      case QuestionType.image:
        return Colors.green;
      case QuestionType.video:
        return Colors.orange;
    }
  }

  String _getTypeLabel(QuestionType type) {
    switch (type) {
      case QuestionType.text:
        return _getLocalizedText('텍스트', 'Matn', 'Текст', 'Văn bản');
      case QuestionType.image:
        return _getLocalizedText('이미지', 'Rasm', 'Картинка', 'Hình');
      case QuestionType.video:
        return _getLocalizedText('비디오', 'Video', 'Видео', 'Video');
    }
  }

  String _getLocalizedText(String ko, String uz, String ru, String vi) {
    switch (widget.language) {
      case AppLanguage.korean:
        return ko;
      case AppLanguage.uzbek:
        return uz;
      case AppLanguage.russian:
        return ru;
      case AppLanguage.vietnamese:
        return vi;
    }
  }
}

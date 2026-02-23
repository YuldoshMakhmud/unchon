import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/question_model.dart';
import '../../service/admin_service.dart';
import '../../service/storage_upload_service.dart';

class AddQuestionScreen extends StatefulWidget {
  final Question? editQuestion;

  const AddQuestionScreen({super.key, this.editQuestion});

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isUploading = false;
  double _uploadProgress = 0;

  // Savol turi
  String _questionType = 'text';

  // Savol matni (4 tilda)
  final _questionKo = TextEditingController();
  final _questionUz = TextEditingController();
  final _questionRu = TextEditingController();
  final _questionVi = TextEditingController();

  // 4 ta javob (har biri 4 tilda)
  final List<Map<String, TextEditingController>> _answers = List.generate(
    4,
    (i) => {
      'ko': TextEditingController(),
      'uz': TextEditingController(),
      'ru': TextEditingController(),
      'vi': TextEditingController(),
    },
  );

  // To'g'ri javob
  String _correctAnswer = 'A';
  final List<String> _answerIds = ['A', 'B', 'C', 'D'];

  // Tushuntirish (4 tilda)
  final _explanationKo = TextEditingController();
  final _explanationUz = TextEditingController();
  final _explanationRu = TextEditingController();
  final _explanationVi = TextEditingController();

  // Kategoriya
  final _categoryController = TextEditingController(text: '교통법규');

  // Media
  File? _imageFile;
  File? _videoFile;
  String? _imageUrl;
  String? _videoUrl;
  final _youtubeUrlController = TextEditingController();

  bool get _isEditing => widget.editQuestion != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadEditData();
    }
  }

  void _loadEditData() {
    final q = widget.editQuestion!;
    _questionType = q.type.name;

    _questionKo.text = q.questionText['ko'] ?? '';
    _questionUz.text = q.questionText['uz'] ?? '';
    _questionRu.text = q.questionText['ru'] ?? '';
    _questionVi.text = q.questionText['vi'] ?? '';

    for (int i = 0; i < q.answers.length && i < 4; i++) {
      _answers[i]['ko']!.text = q.answers[i].answerText['ko'] ?? '';
      _answers[i]['uz']!.text = q.answers[i].answerText['uz'] ?? '';
      _answers[i]['ru']!.text = q.answers[i].answerText['ru'] ?? '';
      _answers[i]['vi']!.text = q.answers[i].answerText['vi'] ?? '';
    }

    _correctAnswer = q.correctAnswerId;

    _explanationKo.text = q.explanation['ko'] ?? '';
    _explanationUz.text = q.explanation['uz'] ?? '';
    _explanationRu.text = q.explanation['ru'] ?? '';
    _explanationVi.text = q.explanation['vi'] ?? '';

    _categoryController.text = q.category;
    _imageUrl = q.imageUrl;
    _videoUrl = q.videoUrl;
    if (_videoUrl != null && _videoUrl!.isNotEmpty) {
      _youtubeUrlController.text = _videoUrl!;
    }
  }

  @override
  void dispose() {
    _questionKo.dispose();
    _questionUz.dispose();
    _questionRu.dispose();
    _questionVi.dispose();
    _explanationKo.dispose();
    _explanationUz.dispose();
    _explanationRu.dispose();
    _explanationVi.dispose();
    _categoryController.dispose();
    _youtubeUrlController.dispose();
    for (final answer in _answers) {
      for (final ctrl in answer.values) {
        ctrl.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );

    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 2),
    );

    if (picked != null) {
      setState(() {
        _videoFile = File(picked.path);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // ID generatsiya
      final id = _isEditing
          ? widget.editQuestion!.id
          : await AdminService.generateNextId(_questionType);

      // Rasm upload
      if (_imageFile != null) {
        setState(() => _isUploading = true);
        _imageUrl = await StorageUploadService.uploadImage(
          file: _imageFile!,
          questionId: id,
          onProgress: (p) => setState(() => _uploadProgress = p),
        );
        setState(() => _isUploading = false);
      }

      // YouTube URL dan videoUrl o'rnatish
      if (_youtubeUrlController.text.trim().isNotEmpty) {
        _videoUrl = _youtubeUrlController.text.trim();
      }

      // Video upload (faqat galereyadan tanlangan bo'lsa)
      if (_videoFile != null) {
        setState(() {
          _isUploading = true;
          _uploadProgress = 0;
        });
        _videoUrl = await StorageUploadService.uploadVideo(
          file: _videoFile!,
          questionId: id,
          onProgress: (p) => setState(() => _uploadProgress = p),
        );
        setState(() => _isUploading = false);
      }

      // Question data tuzish
      final questionData = {
        'id': id,
        'type': _questionType,
        'questionText': {
          'ko': _questionKo.text.trim(),
          'uz': _questionUz.text.trim(),
          'ru': _questionRu.text.trim(),
          'vi': _questionVi.text.trim(),
        },
        'answers': List.generate(4, (i) {
          return {
            'id': _answerIds[i],
            'answerText': {
              'ko': _answers[i]['ko']!.text.trim(),
              'uz': _answers[i]['uz']!.text.trim(),
              'ru': _answers[i]['ru']!.text.trim(),
              'vi': _answers[i]['vi']!.text.trim(),
            },
          };
        }),
        'correctAnswerId': _correctAnswer,
        'explanation': {
          'ko': _explanationKo.text.trim(),
          'uz': _explanationUz.text.trim(),
          'ru': _explanationRu.text.trim(),
          'vi': _explanationVi.text.trim(),
        },
        'category': _categoryController.text.trim(),
        'imageUrl': _imageUrl,
        'videoUrl': _videoUrl,
      };

      // Firestore'ga saqlash
      if (_isEditing) {
        await AdminService.updateQuestion(id, questionData);
      } else {
        await AdminService.addQuestion(questionData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Savol yangilandi!' : 'Savol qo\'shildi!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Xatolik: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Savolni tahrirlash' : 'Yangi savol'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isUploading) ...[
                    CircularProgressIndicator(value: _uploadProgress > 0 ? _uploadProgress : null),
                    const SizedBox(height: 16),
                    Text('Yuklanmoqda... ${(_uploadProgress * 100).toInt()}%'),
                  ] else ...[
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    const Text('Saqlanmoqda...'),
                  ],
                ],
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ======= SAVOL TURI =======
                    _buildSectionTitle('Savol turi'),
                    Row(
                      children: [
                        _buildTypeChip('text', 'Matn', Icons.article, Colors.blue),
                        const SizedBox(width: 8),
                        _buildTypeChip('image', 'Rasm', Icons.image, Colors.green),
                        const SizedBox(width: 8),
                        _buildTypeChip('video', 'Video', Icons.videocam, Colors.orange),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ======= SAVOL MATNI =======
                    _buildSectionTitle('Savol matni'),
                    _buildLangField('🇰🇷 Koreycha', _questionKo, required: true),
                    _buildLangField('🇺🇿 O\'zbekcha', _questionUz, required: true),
                    _buildLangField('🇷🇺 Ruscha', _questionRu),
                    _buildLangField('🇻🇳 Vietnamcha', _questionVi),

                    const SizedBox(height: 20),

                    // ======= RASM / VIDEO =======
                    if (_questionType == 'image') ...[
                      _buildSectionTitle('Rasm yuklash'),
                      _buildMediaPicker(),
                      const SizedBox(height: 20),
                    ],
                    if (_questionType == 'video') ...[
                      _buildSectionTitle('YouTube video URL'),
                      TextFormField(
                        controller: _youtubeUrlController,
                        decoration: InputDecoration(
                          hintText: 'https://www.youtube.com/watch?v=...',
                          prefixIcon: const Icon(Icons.play_circle_outline, color: Colors.red),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        validator: (v) {
                          if (_questionType == 'video' && (v == null || v.trim().isEmpty)) {
                            return 'YouTube URL kiriting';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                    ],

                    // ======= JAVOBLAR =======
                    _buildSectionTitle('Javoblar (4 ta)'),
                    for (int i = 0; i < 4; i++) ...[
                      _buildAnswerSection(i),
                      if (i < 3) const Divider(),
                    ],

                    const SizedBox(height: 16),

                    // ======= TO'G'RI JAVOB =======
                    _buildSectionTitle('To\'g\'ri javob'),
                    Row(
                      children: _answerIds.map((id) {
                        final isSelected = _correctAnswer == id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(id,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : Colors.black87,
                                )),
                            selected: isSelected,
                            selectedColor: Colors.green,
                            onSelected: (selected) {
                              if (selected) setState(() => _correctAnswer = id);
                            },
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // ======= TUSHUNTIRISH =======
                    _buildSectionTitle('Tushuntirish'),
                    _buildLangField('🇰🇷 Koreycha', _explanationKo),
                    _buildLangField('🇺🇿 O\'zbekcha', _explanationUz),
                    _buildLangField('🇷🇺 Ruscha', _explanationRu),
                    _buildLangField('🇻🇳 Vietnamcha', _explanationVi),

                    const SizedBox(height: 20),

                    // ======= KATEGORIYA =======
                    _buildSectionTitle('Kategoriya'),
                    TextFormField(
                      controller: _categoryController,
                      decoration: InputDecoration(
                        hintText: 'Masalan: 교통법규',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // ======= SAQLASH =======
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _save,
                        icon: Icon(_isEditing ? Icons.save : Icons.add),
                        label: Text(
                          _isEditing ? 'Saqlash' : 'Savol qo\'shish',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0047A0),
        ),
      ),
    );
  }

  Widget _buildTypeChip(String type, String label, IconData icon, Color color) {
    final isSelected = _questionType == type;
    return GestureDetector(
      onTap: _isEditing ? null : () => setState(() => _questionType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isSelected ? Colors.white : Colors.grey[700]),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLangField(String label, TextEditingController controller,
      {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        controller: controller,
        maxLines: 2,
        minLines: 1,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Majburiy maydon' : null
            : null,
      ),
    );
  }

  Widget _buildAnswerSection(int index) {
    final id = _answerIds[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: _correctAnswer == id
                    ? Colors.green
                    : const Color(0xFF0047A0),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(id,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 8),
            Text('Javob $id',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            if (_correctAnswer == id)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child:
                    Text('✅ To\'g\'ri', style: TextStyle(color: Colors.green)),
              ),
          ],
        ),
        const SizedBox(height: 6),
        _buildLangField('🇰🇷', _answers[index]['ko']!, required: true),
        _buildLangField('🇺🇿', _answers[index]['uz']!, required: true),
        _buildLangField('🇷🇺', _answers[index]['ru']!),
        _buildLangField('🇻🇳', _answers[index]['vi']!),
      ],
    );
  }

  Widget _buildMediaPicker() {
    return Column(
      children: [
        if (_questionType == 'image' || _questionType == 'video') ...[
          // Rasm
          InkWell(
            onTap: _pickImage,
            child: Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: _imageFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_imageFile!, fit: BoxFit.cover),
                    )
                  : _imageUrl != null && _imageUrl!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(_imageUrl!, fit: BoxFit.cover,
                              errorBuilder: (_, e, st) {
                            return _buildMediaPlaceholder(
                                Icons.image, 'Rasm tanlash');
                          }),
                        )
                      : _buildMediaPlaceholder(Icons.image, 'Rasm tanlash (galereyadan)'),
            ),
          ),
        ],

        if (_questionType == 'video') ...[
          const SizedBox(height: 12),
          // Video
          InkWell(
            onTap: _pickVideo,
            child: Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _videoFile != null ? Icons.check_circle : Icons.videocam,
                    color: _videoFile != null ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _videoFile != null
                        ? 'Video tanlandi ✅'
                        : _videoUrl != null
                            ? 'Video mavjud (o\'zgartirish)'
                            : 'Video tanlash (galereyadan)',
                    style: TextStyle(
                      color:
                          _videoFile != null ? Colors.green : Colors.orange[800],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMediaPlaceholder(IconData icon, String text) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 40, color: Colors.grey),
        const SizedBox(height: 8),
        Text(text, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}

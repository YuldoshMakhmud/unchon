import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_collections.dart';
import '../../../question/data/models/question_model.dart';

abstract class AdminQuestionRemoteDataSource {
  Future<List<QuestionModel>> getAllQuestions();
  Future<void> addQuestion(Map<String, dynamic> data);
  Future<void> updateQuestion(String id, Map<String, dynamic> data);
  Future<void> deleteQuestion(String id);
  Future<String> generateNextId(String type);
}

class AdminQuestionRemoteDataSourceImpl
    implements AdminQuestionRemoteDataSource {
  final FirebaseFirestore _firestore;
  AdminQuestionRemoteDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  CollectionReference get _ref =>
      _firestore.collection(FirestoreCollections.questions);

  @override
  Future<List<QuestionModel>> getAllQuestions() async {
    final snapshot = await _ref.orderBy('id').get();
    return snapshot.docs
        .map((d) => QuestionModel.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addQuestion(Map<String, dynamic> data) =>
      _ref.doc(data['id'] as String).set(data);

  @override
  Future<void> updateQuestion(String id, Map<String, dynamic> data) =>
      _ref.doc(id).update(data);

  @override
  Future<void> deleteQuestion(String id) => _ref.doc(id).delete();

  @override
  Future<String> generateNextId(String type) async {
    final prefix = type == 'text'
        ? 'T'
        : type == 'image'
            ? 'I'
            : 'V';
    final snapshot = await _ref.get();
    final ids = snapshot.docs
        .map((d) => d.id)
        .where((id) => id.startsWith(prefix))
        .toList();
    int max = 0;
    for (final id in ids) {
      final n = int.tryParse(id.substring(1)) ?? 0;
      if (n > max) max = n;
    }
    return '$prefix${(max + 1).toString().padLeft(3, '0')}';
  }
}

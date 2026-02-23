import 'dart:io';
import '../../../home/data/models/banner_model.dart';
import '../../../home/domain/entities/banner.dart';
import '../../../question/domain/entities/question.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_question_remote_data_source.dart';
import '../datasources/storage_data_source.dart';
import '../../../home/data/datasources/banner_remote_data_source.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminQuestionRemoteDataSource _questionDataSource;
  final BannerRemoteDataSource _bannerDataSource;
  final StorageDataSource _storageDataSource;
  final void Function() _clearQuestionCache;

  AdminRepositoryImpl({
    required AdminQuestionRemoteDataSource questionDataSource,
    required BannerRemoteDataSource bannerDataSource,
    required StorageDataSource storageDataSource,
    required void Function() clearQuestionCache,
  })  : _questionDataSource = questionDataSource,
        _bannerDataSource = bannerDataSource,
        _storageDataSource = storageDataSource,
        _clearQuestionCache = clearQuestionCache;

  @override
  Future<List<Question>> getAllQuestions() async {
    final models = await _questionDataSource.getAllQuestions();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addQuestion(Map<String, dynamic> data) async {
    await _questionDataSource.addQuestion(data);
    _clearQuestionCache();
  }

  @override
  Future<void> updateQuestion(String id, Map<String, dynamic> data) async {
    await _questionDataSource.updateQuestion(id, data);
    _clearQuestionCache();
  }

  @override
  Future<void> deleteQuestion(String id) async {
    await _questionDataSource.deleteQuestion(id);
    _clearQuestionCache();
  }

  @override
  Future<String> generateNextId(String type) =>
      _questionDataSource.generateNextId(type);

  @override
  Future<List<AppBanner>> getAllBanners() async {
    final models = await _bannerDataSource.getAllBanners()
      ..sort((a, b) => a.order.compareTo(b.order));
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addBanner(AppBanner banner) =>
      _bannerDataSource.addBanner(BannerDataModel.fromEntity(banner));

  @override
  Future<void> updateBanner(String id, Map<String, dynamic> data) =>
      _bannerDataSource.updateBanner(id, data);

  @override
  Future<void> deleteBanner(String id) => _bannerDataSource.deleteBanner(id);

  @override
  Future<void> toggleBannerActive(String id, bool isActive) =>
      _bannerDataSource.updateBanner(id, {'isActive': isActive});

  @override
  Future<int> getNextBannerOrder() => _bannerDataSource.getNextOrder();

  @override
  Future<String> uploadQuestionImage({
    required File file,
    required String questionId,
    void Function(double progress)? onProgress,
  }) =>
      _storageDataSource.uploadQuestionImage(
        file: file,
        questionId: questionId,
        onProgress: onProgress,
      );

  @override
  Future<String> uploadBannerImage({
    required File file,
    required String bannerId,
    void Function(double progress)? onProgress,
  }) =>
      _storageDataSource.uploadBannerImage(
        file: file,
        bannerId: bannerId,
        onProgress: onProgress,
      );

  @override
  Future<void> deleteStorageFile(String downloadUrl) =>
      _storageDataSource.deleteFile(downloadUrl);
}

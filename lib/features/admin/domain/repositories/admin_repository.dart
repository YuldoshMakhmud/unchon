import 'dart:io';
import '../../../home/domain/entities/banner.dart';
import '../../../question/domain/entities/question.dart';

abstract class AdminRepository {
  // Questions
  Future<List<Question>> getAllQuestions();
  Future<void> addQuestion(Map<String, dynamic> data);
  Future<void> updateQuestion(String id, Map<String, dynamic> data);
  Future<void> deleteQuestion(String id);
  Future<String> generateNextId(String type);

  // Banners
  Future<List<AppBanner>> getAllBanners();
  Future<void> addBanner(AppBanner banner);
  Future<void> updateBanner(String id, Map<String, dynamic> data);
  Future<void> deleteBanner(String id);
  Future<void> toggleBannerActive(String id, bool isActive);
  Future<int> getNextBannerOrder();

  // Storage
  Future<String> uploadQuestionImage({
    required File file,
    required String questionId,
    void Function(double progress)? onProgress,
  });
  Future<String> uploadBannerImage({
    required File file,
    required String bannerId,
    void Function(double progress)? onProgress,
  });
  Future<void> deleteStorageFile(String downloadUrl);
}

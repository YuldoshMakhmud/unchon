import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageUploadService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Rasm yuklash → download URL qaytarish
  static Future<String> uploadImage({
    required File file,
    required String questionId,
    Function(double progress)? onProgress,
  }) async {
    final fileName = '${questionId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('questions/images/$fileName');

    final uploadTask = ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    // Progress tracking
    if (onProgress != null) {
      uploadTask.snapshotEvents.listen((event) {
        final progress = event.bytesTransferred / event.totalBytes;
        onProgress(progress);
      });
    }

    await uploadTask;
    return await ref.getDownloadURL();
  }

  /// Video yuklash → download URL qaytarish
  static Future<String> uploadVideo({
    required File file,
    required String questionId,
    Function(double progress)? onProgress,
  }) async {
    final fileName = '${questionId}_${DateTime.now().millisecondsSinceEpoch}.mp4';
    final ref = _storage.ref().child('questions/videos/$fileName');

    final uploadTask = ref.putFile(
      file,
      SettableMetadata(contentType: 'video/mp4'),
    );

    if (onProgress != null) {
      uploadTask.snapshotEvents.listen((event) {
        final progress = event.bytesTransferred / event.totalBytes;
        onProgress(progress);
      });
    }

    await uploadTask;
    return await ref.getDownloadURL();
  }

  /// Banner rasmi yuklash → download URL qaytarish
  static Future<String> uploadBannerImage({
    required File file,
    required String bannerId,
    Function(double progress)? onProgress,
  }) async {
    final fileName = '${bannerId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('banners/$fileName');

    final uploadTask = ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    if (onProgress != null) {
      uploadTask.snapshotEvents.listen((event) {
        final progress = event.bytesTransferred / event.totalBytes;
        onProgress(progress);
      });
    }

    await uploadTask;
    return await ref.getDownloadURL();
  }

  /// Storage'dan faylni o'chirish (URL bo'yicha)
  static Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      // Fayl topilmasa ignore qilish
    }
  }
}

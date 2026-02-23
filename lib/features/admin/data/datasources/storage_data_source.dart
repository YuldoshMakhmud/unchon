import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

abstract class StorageDataSource {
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
  Future<void> deleteFile(String downloadUrl);
}

class StorageDataSourceImpl implements StorageDataSource {
  final FirebaseStorage _storage;
  StorageDataSourceImpl({required FirebaseStorage storage})
      : _storage = storage;

  @override
  Future<String> uploadQuestionImage({
    required File file,
    required String questionId,
    void Function(double progress)? onProgress,
  }) async {
    final name = '${questionId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return _upload(
      file: file,
      path: 'questions/images/$name',
      contentType: 'image/jpeg',
      onProgress: onProgress,
    );
  }

  @override
  Future<String> uploadBannerImage({
    required File file,
    required String bannerId,
    void Function(double progress)? onProgress,
  }) async {
    final name = '${bannerId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return _upload(
      file: file,
      path: 'banners/$name',
      contentType: 'image/jpeg',
      onProgress: onProgress,
    );
  }

  @override
  Future<void> deleteFile(String downloadUrl) async {
    try {
      await _storage.refFromURL(downloadUrl).delete();
    } catch (_) {}
  }

  Future<String> _upload({
    required File file,
    required String path,
    required String contentType,
    void Function(double progress)? onProgress,
  }) async {
    final ref = _storage.ref().child(path);
    final task = ref.putFile(file, SettableMetadata(contentType: contentType));
    if (onProgress != null) {
      task.snapshotEvents.listen((e) {
        onProgress(e.bytesTransferred / e.totalBytes);
      });
    }
    await task;
    return ref.getDownloadURL();
  }
}

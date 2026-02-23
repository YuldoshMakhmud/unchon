import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/data/datasources/banner_remote_data_source.dart';
import '../../../question/presentation/providers/question_providers.dart';
import '../../data/datasources/admin_question_remote_data_source.dart';
import '../../data/datasources/storage_data_source.dart';
import '../../data/repositories/admin_repository_impl.dart';
import '../../domain/repositories/admin_repository.dart';

// --- Data sources ---
final adminQuestionRemoteDataSourceProvider =
    Provider<AdminQuestionRemoteDataSource>(
  (ref) => AdminQuestionRemoteDataSourceImpl(
    firestore: FirebaseFirestore.instance,
  ),
);

final storageDataSourceProvider = Provider<StorageDataSource>(
  (ref) => StorageDataSourceImpl(storage: FirebaseStorage.instance),
);

// --- Repository ---
final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepositoryImpl(
    questionDataSource: ref.watch(adminQuestionRemoteDataSourceProvider),
    bannerDataSource: ref.watch(bannerRemoteDataSourceProviderForAdmin),
    storageDataSource: ref.watch(storageDataSourceProvider),
    clearQuestionCache: () {
      ref.read(questionRepositoryProvider).clearCache();
    },
  ),
);

// Banner remote data source (admin üçün alohida instance kerak emas,
// lekin circular dependency bo'lmasligi uchun to'g'ridan-to'g'ri yaratamiz)
final bannerRemoteDataSourceProviderForAdmin = Provider<BannerRemoteDataSource>(
  (ref) => BannerRemoteDataSourceImpl(firestore: FirebaseFirestore.instance),
);

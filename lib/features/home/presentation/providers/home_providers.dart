import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/banner_remote_data_source.dart';
import '../../data/repositories/banner_repository_impl.dart';
import '../../domain/entities/banner.dart';
import '../../domain/repositories/banner_repository.dart';
import '../../domain/usecases/get_active_banners.dart';

// --- Data source ---
final bannerRemoteDataSourceProvider = Provider<BannerRemoteDataSource>(
  (ref) => BannerRemoteDataSourceImpl(firestore: FirebaseFirestore.instance),
);

// --- Repository ---
final bannerRepositoryProvider = Provider<BannerRepository>(
  (ref) => BannerRepositoryImpl(
    remoteDataSource: ref.watch(bannerRemoteDataSourceProvider),
  ),
);

// --- Active banners ---
final activeBannersProvider = FutureProvider<List<AppBanner>>(
  (ref) => GetActiveBanners(ref.watch(bannerRepositoryProvider)).call(),
);

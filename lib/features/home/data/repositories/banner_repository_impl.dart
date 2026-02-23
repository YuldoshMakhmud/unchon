import '../../domain/entities/banner.dart';
import '../../domain/repositories/banner_repository.dart';
import '../datasources/banner_remote_data_source.dart';
import '../models/banner_model.dart';

class BannerRepositoryImpl implements BannerRepository {
  final BannerRemoteDataSource _remote;
  BannerRepositoryImpl({required BannerRemoteDataSource remoteDataSource})
      : _remote = remoteDataSource;

  @override
  Future<List<AppBanner>> getActiveBanners() async {
    final models = await _remote.getAllBanners();
    final active = models.where((m) => m.isActive).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return active.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<AppBanner>> getAllBanners() async {
    final models = await _remote.getAllBanners()
      ..sort((a, b) => a.order.compareTo(b.order));
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addBanner(AppBanner banner) =>
      _remote.addBanner(BannerDataModel.fromEntity(banner));

  @override
  Future<void> updateBanner(String id, Map<String, dynamic> data) =>
      _remote.updateBanner(id, data);

  @override
  Future<void> toggleBannerActive(String id, bool isActive) =>
      _remote.updateBanner(id, {'isActive': isActive});

  @override
  Future<void> deleteBanner(String id) => _remote.deleteBanner(id);

  @override
  Future<int> getNextOrder() => _remote.getNextOrder();
}

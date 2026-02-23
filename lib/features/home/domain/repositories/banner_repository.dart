import '../entities/banner.dart';

abstract class BannerRepository {
  Future<List<AppBanner>> getActiveBanners();
  Future<List<AppBanner>> getAllBanners();
  Future<void> addBanner(AppBanner banner);
  Future<void> updateBanner(String id, Map<String, dynamic> data);
  Future<void> toggleBannerActive(String id, bool isActive);
  Future<void> deleteBanner(String id);
  Future<int> getNextOrder();
}

import '../entities/banner.dart';
import '../repositories/banner_repository.dart';

class GetActiveBanners {
  final BannerRepository _repository;
  GetActiveBanners(this._repository);

  Future<List<AppBanner>> call() => _repository.getActiveBanners();
}

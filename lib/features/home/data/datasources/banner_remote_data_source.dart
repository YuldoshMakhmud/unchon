import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/firestore_collections.dart';
import '../models/banner_model.dart';

abstract class BannerRemoteDataSource {
  Future<List<BannerDataModel>> getAllBanners();
  Future<void> addBanner(BannerDataModel banner);
  Future<void> updateBanner(String id, Map<String, dynamic> data);
  Future<void> deleteBanner(String id);
  Future<int> getNextOrder();
}

class BannerRemoteDataSourceImpl implements BannerRemoteDataSource {
  final FirebaseFirestore _firestore;
  BannerRemoteDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  CollectionReference get _ref =>
      _firestore.collection(FirestoreCollections.banners);

  @override
  Future<List<BannerDataModel>> getAllBanners() async {
    final snapshot = await _ref.get();
    return snapshot.docs
        .map((d) => BannerDataModel.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addBanner(BannerDataModel banner) =>
      _ref.doc(banner.id).set(banner.toJson());

  @override
  Future<void> updateBanner(String id, Map<String, dynamic> data) =>
      _ref.doc(id).update(data);

  @override
  Future<void> deleteBanner(String id) => _ref.doc(id).delete();

  @override
  Future<int> getNextOrder() async {
    final snapshot = await _ref.get();
    if (snapshot.docs.isEmpty) return 1;
    int max = 0;
    for (final doc in snapshot.docs) {
      final order = (doc.data() as Map<String, dynamic>)['order'] as int? ?? 0;
      if (order > max) max = order;
    }
    return max + 1;
  }
}

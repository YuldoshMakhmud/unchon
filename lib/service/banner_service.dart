import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/banner_model.dart';

class BannerService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _bannersRef =
      _firestore.collection('banners');

  /// Faqat aktiv bannerlarni olish (homepage uchun)
  static Future<List<BannerModel>> getActiveBanners() async {
    final snapshot = await _bannersRef.get();

    final banners = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return BannerModel.fromJson(data);
    }).where((b) => b.isActive).toList();

    banners.sort((a, b) => a.order.compareTo(b.order));
    return banners;
  }

  /// Barcha bannerlarni olish (admin uchun)
  static Future<List<BannerModel>> getAllBanners() async {
    final snapshot = await _bannersRef.get();

    final banners = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return BannerModel.fromJson(data);
    }).toList();

    banners.sort((a, b) => a.order.compareTo(b.order));
    return banners;
  }

  /// Yangi banner qo'shish
  static Future<void> addBanner(BannerModel banner) async {
    await _bannersRef.doc(banner.id).set(banner.toJson());
  }

  /// Bannerni yangilash
  static Future<void> updateBanner(
      String id, Map<String, dynamic> data) async {
    await _bannersRef.doc(id).update(data);
  }

  /// Banner active/inactive qilish
  static Future<void> toggleBannerActive(String id, bool isActive) async {
    await _bannersRef.doc(id).update({'isActive': isActive});
  }

  /// Bannerni o'chirish
  static Future<void> deleteBanner(String id) async {
    await _bannersRef.doc(id).delete();
  }

  /// Keyingi tartib raqamini olish
  static Future<int> getNextOrder() async {
    final snapshot = await _bannersRef.get();

    if (snapshot.docs.isEmpty) return 1;

    int maxOrder = 0;
    for (final doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final order = data['order'] as int? ?? 0;
      if (order > maxOrder) maxOrder = order;
    }
    return maxOrder + 1;
  }
}

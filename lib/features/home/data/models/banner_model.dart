import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/banner.dart';

class BannerDataModel {
  final String id;
  final String imageUrl;
  final String title;
  final String linkUrl;
  final bool isActive;
  final int order;
  final DateTime createdAt;

  const BannerDataModel({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.linkUrl,
    required this.isActive,
    required this.order,
    required this.createdAt,
  });

  factory BannerDataModel.fromJson(Map<String, dynamic> json) =>
      BannerDataModel(
        id: json['id'] as String? ?? '',
        imageUrl: json['imageUrl'] as String? ?? '',
        title: json['title'] as String? ?? '',
        linkUrl: json['linkUrl'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? true,
        order: json['order'] as int? ?? 0,
        createdAt: json['createdAt'] is Timestamp
            ? (json['createdAt'] as Timestamp).toDate()
            : DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
                DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'imageUrl': imageUrl,
        'title': title,
        'linkUrl': linkUrl,
        'isActive': isActive,
        'order': order,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  AppBanner toEntity() => AppBanner(
        id: id,
        imageUrl: imageUrl,
        title: title,
        linkUrl: linkUrl,
        isActive: isActive,
        order: order,
        createdAt: createdAt,
      );

  factory BannerDataModel.fromEntity(AppBanner entity) => BannerDataModel(
        id: entity.id,
        imageUrl: entity.imageUrl,
        title: entity.title,
        linkUrl: entity.linkUrl,
        isActive: entity.isActive,
        order: entity.order,
        createdAt: entity.createdAt,
      );
}

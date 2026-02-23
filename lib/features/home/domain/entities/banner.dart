class AppBanner {
  final String id;
  final String imageUrl;
  final String title;
  final String linkUrl;
  final bool isActive;
  final int order;
  final DateTime createdAt;

  const AppBanner({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.linkUrl,
    required this.isActive,
    required this.order,
    required this.createdAt,
  });
}

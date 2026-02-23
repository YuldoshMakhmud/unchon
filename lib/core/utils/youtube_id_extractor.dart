class YoutubeIdExtractor {
  YoutubeIdExtractor._();

  /// YouTube URL dan video ID ajratib olish
  /// Qo'llab-quvvatlangan formatlar:
  ///   https://www.youtube.com/watch?v=VIDEO_ID
  ///   https://youtu.be/VIDEO_ID
  static String? extract(String? url) {
    if (url == null || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    // youtube.com/watch?v=ID
    if (uri.host.contains('youtube.com') &&
        uri.queryParameters.containsKey('v')) {
      return uri.queryParameters['v'];
    }
    // youtu.be/ID
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    return null;
  }
}

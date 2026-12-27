/// Picks the exercise video the app should play.
///
/// The API returns `video` (480p when available, otherwise 1080p) plus a
/// `videos` map with `480`, `1080` and `4k` keys. The app always plays 1080p.
class VideoUrlHelper {
  const VideoUrlHelper._();

  static final RegExp _lowOrHighRes = RegExp(r'/vital-media/(?:480|4k)/');

  /// Returns the 1080p URL for an API workout/exercise JSON map, or `''`.
  ///
  /// Order: `videos['1080']` -> `video` / `video_url` (a 480p / 4k vital-media
  /// URL is mapped to its 1080p twin) -> `''`. Non-vital media (for example a
  /// dataset `.gif`) is returned unchanged.
  static String from1080(Map<dynamic, dynamic> json) {
    final videos = json['videos'];
    if (videos is Map) {
      final v = _clean(videos['1080']);
      if (v.isNotEmpty) return _https(v);
    }
    return prefer1080(_clean(json['video']).isNotEmpty
        ? json['video']
        : json['video_url']);
  }

  /// Maps a single video URL to its 1080p version when it is a vital-media URL.
  static String prefer1080(dynamic url) {
    final raw = _clean(url);
    if (raw.isEmpty) return '';
    return _https(raw.replaceFirst(_lowOrHighRes, '/vital-media/1080/'));
  }

  /// `true` for animated images (dataset `.gif`s) that `VideoPlayer` cannot play.
  static bool isGif(String url) =>
      Uri.tryParse(url.trim())?.path.toLowerCase().endsWith('.gif') ?? false;

  static String _clean(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text == 'null' ? '' : text;
  }

  static String _https(String url) =>
      url.startsWith('http://') ? url.replaceFirst('http://', 'https://') : url;
}

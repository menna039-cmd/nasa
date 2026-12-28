/// One "Astronomy Picture of the Day" entry.
class Apod {
  const Apod({
    required this.date,
    required this.title,
    required this.explanation,
    required this.imageUrl,
    required this.pageUrl,
    required this.mediaType,
    this.credit = '',
    this.videoUrl = '',
  });

  final String date; // yyyy-MM-dd
  final String title;
  final String explanation;
  final String imageUrl;
  final String pageUrl;
  final String mediaType;
  final String credit;

  /// YouTube embed or MP4 link, empty for pictures.
  final String videoUrl;

  bool get isVideo => mediaType == 'video';

  /// Accepts both the NASA response and our own Firestore document.
  factory Apod.fromJson(Map<String, dynamic> json) => Apod(
        date: json['date']?.toString() ?? '',
        title: _plain(json['title']),
        explanation: _plain(json['explanation'])
            .replaceFirst(RegExp(r'^Explanation:\s*'), '')
            .replaceFirst(RegExp(r"\s*Tomorrow['’]s (picture|image)\s*:.*$"), ''),
        imageUrl: json['hdurl']?.toString() ?? '',
        pageUrl: (json['permalink'] ?? json['url'])?.toString() ?? '',
        mediaType: json['media_type']?.toString() ?? 'image',
        credit: _plain(json['credit'] ?? json['copyright']),
        videoUrl: json['video_url']?.toString() ?? _findVideo(json['basic_html']),
      );

  Map<String, dynamic> toJson() => {
        'date': date,
        'title': title,
        'explanation': explanation,
        'hdurl': imageUrl,
        'url': pageUrl,
        'media_type': mediaType,
        'credit': credit,
        'video_url': videoUrl,
      };

  /// YouTube video id, or null when the video is a normal file.
  String? get youtubeId =>
      RegExp(r'youtube(?:-nocookie)?\.com/embed/([\w-]{11})').firstMatch(videoUrl)?.group(1);

  /// The video link exists only inside the HTML version of the entry.
  static String _findVideo(Object? html) {
    final match = RegExp(r'<(?:iframe|source|video)\b[^>]*?\ssrc="([^"]+)"')
        .firstMatch(html?.toString() ?? '');
    final src = (match?.group(1) ?? '').replaceAll('&amp;', '&');
    return src.startsWith('//') ? 'https:$src' : src;
  }

  /// NASA sends HTML in some fields, so strip tags and common entities.
  static String _plain(Object? value) => (value?.toString() ?? '')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAllMapped(RegExp(r'&#(\d{1,6});'), (m) => String.fromCharCode(int.parse(m[1]!)))
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&quot;', '"')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// One article from Spaceflight News API.
class Article {
  const Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.url,
    required this.imageUrl,
    required this.source,
    required this.publishedAt,
  });

  final int id;
  final String title;
  final String summary;
  final String url;
  final String imageUrl;
  final String source;
  final String publishedAt;

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: (json['id'] as num?)?.toInt() ?? 0,
        title: json['title'] as String? ?? '',
        summary: json['summary'] as String? ?? '',
        url: json['url'] as String? ?? '',
        imageUrl: json['image_url'] as String? ?? '',
        source: json['news_site'] as String? ?? '',
        publishedAt: json['published_at'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'url': url,
        'image_url': imageUrl,
        'news_site': source,
        'published_at': publishedAt,
      };
}

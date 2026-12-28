import '../../../core/api_client.dart';
import '../domain/article.dart';

class NewsRepository {
  NewsRepository([ApiClient? client]) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<(List<Article>, bool)> latest(int limit) async {
    final uri = Uri.https('api.spaceflightnewsapi.net', '/v4/articles/', {'limit': '$limit'});
    final result = await _client.getJson(uri);
    return mapResult(
      result,
      (data) => (data['results'] as List)
          .map((e) => Article.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

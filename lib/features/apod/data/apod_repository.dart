import '../../../core/api_client.dart';
import '../domain/apod.dart';

/// NASA Science APOD API (no key). Replaces the retired api.nasa.gov endpoint.
class ApodRepository {
  ApodRepository([ApiClient? client]) : _client = client ?? ApiClient();

  final ApiClient _client;
  static const _host = 'science.nasa.gov';
  static const _path = '/wp-json/wp/v2/apod-basic';

  Future<(List<Apod>, bool)> latest() => _list({'per_page': '1', 'page': '1'});

  Future<(List<Apod>, bool)> month(DateTime month) {
    final now = DateTime.now();
    final first = DateTime(month.year, month.month);
    var last = DateTime(month.year, month.month + 1, 0);
    if (last.isAfter(now)) last = now;
    return _list({'date_from': _short(first), 'date_to': _short(last), 'per_page': '31'});
  }

  Future<(List<Apod>, bool)> byDate(DateTime date) async {
    final result = await _client.getJson(Uri.https(_host, '$_path/${_short(date)}'));
    return mapResult(result, _parse);
  }

  Future<(List<Apod>, bool)> _list(Map<String, String> query) async {
    final result = await _client.getJson(Uri.https(_host, _path, query));
    return mapResult(result, _parse);
  }

  /// The API returns a list for ranges and may return one object for a date.
  List<Apod> _parse(dynamic data) {
    final items = data is List ? data : [data];
    final list = items
        .whereType<Map<String, dynamic>>()
        .map(Apod.fromJson)
        .where((a) => a.date.isNotEmpty)
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// The API expects dates as yyMMdd.
  String _short(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.year % 100)}${two(d.month)}${two(d.day)}';
  }
}

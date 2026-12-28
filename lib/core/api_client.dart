import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'errors.dart';

/// Result of a GET request. [fromCache] is true when the network failed.
class ApiResult {
  const ApiResult(this.data, {this.fromCache = false});
  final dynamic data;
  final bool fromCache;
}

/// GET + JSON decoding with a timeout and an offline cache.
class ApiClient {
  Future<ApiResult> getJson(Uri uri) async {
    final key = 'cache:$uri';
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) throw ServerException(response.statusCode);
      final body = utf8.decode(response.bodyBytes);
      final data = jsonDecode(body);
      try {
        await (await SharedPreferences.getInstance()).setString(key, body);
      } catch (_) {
        // A failed cache write must not fail the request.
      }
      return ApiResult(data);
    } catch (_) {
      final cached = (await SharedPreferences.getInstance()).getString(key);
      if (cached == null) rethrow;
      return ApiResult(jsonDecode(cached), fromCache: true);
    }
  }
}

/// Helper so repositories can return (model, fromCache).
(T, bool) mapResult<T>(ApiResult result, T Function(dynamic) parse) =>
    (parse(result.data), result.fromCache);

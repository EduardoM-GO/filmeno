import 'package:fpdart/fpdart.dart';

import '../../shared/exceptions/falha.dart';
import 'cache_repository.dart';
import 'functional_client.dart';

class CachedFunctionalClient {
  final FunctionalClient _client;
  final CacheRepository _cache;

  CachedFunctionalClient(this._client, this._cache);

  TaskEither<Falha, Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? params,
    Duration? cacheTtl,
  }) {
    final cacheKey = _buildCacheKey(endpoint, params);

    return _cache.getCache(cacheKey).flatMap((cachedData) {
      if (cachedData != null) {
        return TaskEither.right(cachedData);
      }

      return _client.get(endpoint, params: params).flatMap((data) {
        return _cache
            .setCache(_buildCacheKey(endpoint, params), data, ttl: cacheTtl)
            .map((_) => data);
      });
    });
  }

  String _buildCacheKey(String endpoint, Map<String, String>? params) {
    final buffer = StringBuffer(endpoint);
    if (params != null && params.isNotEmpty) {
      buffer.write('?');
      final sortedKeys = params.keys.toList()..sort();
      for (final key in sortedKeys) {
        buffer.write('$key=${params[key]}&');
      }
    }
    return buffer.toString();
  }
}

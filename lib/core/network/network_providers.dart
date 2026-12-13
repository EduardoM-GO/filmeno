import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'cached_functional_client.dart';
import 'cache_repository.dart';
import 'functional_client.dart';

import '../../../core/local_storage/sembast_provider.dart';

part 'network_providers.g.dart';

@riverpod
http.Client httpClient(Ref ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
}

@riverpod
FunctionalClient functionalClient(Ref ref) {
  final httpClient = ref.watch(httpClientProvider);
  return FunctionalClient(httpClient);
}

@riverpod
Future<CacheRepository> cacheRepository(Ref ref) async {
  final db = await ref.watch(sembastDatabaseProvider.future);
  return CacheRepository(db);
}

@riverpod
Future<CachedFunctionalClient> cachedFunctionalClient(Ref ref) async {
  final client = ref.watch(functionalClientProvider);
  final cache = await ref.watch(cacheRepositoryProvider.future);
  return CachedFunctionalClient(client, cache);
}

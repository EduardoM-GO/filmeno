import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/network/cached_functional_client.dart';
import '../../../core/network/network_providers.dart';
import '../../../shared/exceptions/falha.dart';
import '../domain/search_result.dart';

final class SearchRepository {
  final Future<CachedFunctionalClient> _clientFuture;
  SearchRepository(this._clientFuture);

  Future<CachedFunctionalClient> get _client => _clientFuture;

  TaskEither<Falha, List<SearchResult>> searchMulti(String query) {
    if (query.isEmpty) return TaskEither.right([]);

    return TaskEither.tryCatch(
      () async {
        final client = await _clientFuture;
        return client.get(
          '/search/multi',
          params: {
            'query': query,
            'include_adult': 'true',
            'language': 'pt-BR',
          },
          cacheTtl: const Duration(minutes: 5),
        );
      },
      (error, stack) => FalhaDesconhecida(msg: 'Erro inesperado: $error', erro: error, stack: stack),
    ).map((response) {
      final results = response['results'] as List;
      return results
          .map((m) => SearchResult.fromMap(m))
          .where((result) => result.mediaType.isSupported)
          .toList();
    });
  }
}

// Provider para o repositório
final searchRepositoryProvider = Provider((ref) {
  final clientFuture = ref.watch(cachedFunctionalClientProvider.future);
  return SearchRepository(clientFuture);
});
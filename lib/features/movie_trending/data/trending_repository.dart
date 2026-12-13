import 'package:filmeno/core/network/network_providers.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/network/cached_functional_client.dart';
import '../../../shared/exceptions/falha.dart';
import '../domain/trending_movie.dart';

class TrendingRepository {
  final Future<CachedFunctionalClient> _clientFuture;
  TrendingRepository(this._clientFuture);

  TaskEither<Falha, List<TrendingMovie>> getTrendingMovies({int page = 1}) {
    return TaskEither<Falha, CachedFunctionalClient>.tryCatch(
      () async => _clientFuture,
      (error, stack) => FalhaDesconhecida(
          msg: 'Erro inesperado: $error', erro: error, stack: stack),
    )
        .flatMap((client) => client.get(
              '/trending/all/day',
              params: {
                'language': 'pt-BR',
                'page': '$page',
              },
              cacheTtl: const Duration(minutes: 10),
            ))
        .map((response) {
      final results = response['results'] as List;
      return results
          .map((m) => TrendingMovie.fromMap(m))
          .where((item) => item.mediaType.isSupported)
          .toList();
    });
  }
}

final trendingRepositoryProvider =
    Provider.autoDispose<TrendingRepository>((ref) {
  final clientFuture = ref.watch(cachedFunctionalClientProvider.future);
  return TrendingRepository(clientFuture);
});

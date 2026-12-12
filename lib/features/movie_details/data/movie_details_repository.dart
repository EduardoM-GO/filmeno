import 'package:filmeno/features/movie_details/domain/watch_provider.dart';
import 'package:filmeno/features/movie_search/domain/enums/media_type_enum.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/network/cached_functional_client.dart';
import '../../../core/network/network_providers.dart';
import '../../../shared/exceptions/falha.dart';
import '../domain/movie_details.dart';

class MovieDetailsRepository {
  final Future<CachedFunctionalClient> _clientFuture;
  MovieDetailsRepository(this._clientFuture);

  Future<CachedFunctionalClient> get _client => _clientFuture;

  TaskEither<Falha, MovieDetails> getDetails({
    required int mediaId,
    required MediaTypeEnum mediaType,
  }) {
    return TaskEither.tryCatch(
      () async {
        final client = await _clientFuture;
        return client.get(
          '/${mediaType.endpointSegment}/$mediaId',
          params: {
            'append_to_response': 'credits,watch/providers',
            'language': 'pt-BR',
          },
          cacheTtl: const Duration(hours: 1),
        );
      },
      (error, stack) => FalhaDesconhecida(msg: 'Erro inesperado: $error', erro: error, stack: stack),
    ).map((response) {
      final providersData = response['watch/providers']?['results']?['BR'];
      final flatrate = providersData?['flatrate'] as List? ?? [];

      // Mapeamos para o nosso modelo
      final providers = flatrate.map((p) => WatchProvider.fromMap(p)).toList();
      final link = providersData?['link'] as String?;

      return MovieDetails.fromMap(
        map: response,
        providers: providers,
        watchLink: link ?? '',
        mediaType: mediaType,
      );
    });
  }
}

final movieDetailsRepositoryProvider = Provider((ref) {
  final clientFuture = ref.watch(cachedFunctionalClientProvider.future);
  return MovieDetailsRepository(clientFuture);
});
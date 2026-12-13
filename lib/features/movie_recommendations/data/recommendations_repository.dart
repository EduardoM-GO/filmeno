import 'package:fpdart/fpdart.dart';
import 'package:sembast/sembast.dart';

import '../../../core/network/cached_functional_client.dart';
import '../../../shared/exceptions/falha.dart';
import '../../movie_search/domain/enums/media_type_enum.dart';
import '../../movie_trending/domain/trending_movie.dart' show TrendingMovie;
import '../domain/recommended_movie.dart';

class RecommendationsRepository {
  final Future<CachedFunctionalClient> _clientFuture;
  final Database _db;

  final _profileStore = intMapStoreFactory.store('user_profile');
  final _moviesStore = stringMapStoreFactory.store('movies_interactions');
  final int _profileKey = 1;

  RecommendationsRepository(this._clientFuture, this._db);

  /// Busca títulos recomendados baseados na matriz de gêneros local.
  TaskEither<Falha, List<RecommendedMovie>> getRecommendedMovies() {
    return TaskEither.tryCatch(
      () async {
        final client = await _clientFuture;
        // 1. Buscar as pontuações de gêneros no Sembast
        final profileDoc = await _profileStore.record(_profileKey).get(_db);

        // Se o perfil não existir ou não tiver pontos, retorna vazio (a UI fará o fallback)
        if (profileDoc == null || profileDoc['genres_score'] == null) {
          return <RecommendedMovie>[];
        }

        final scores = Map<String, int>.from(profileDoc['genres_score'] as Map);

        // 2. Filtrar os 3 gêneros com maior pontuação (e que sejam positivos)
        final topGenres = scores.entries
            .where((entry) => entry.value > 0)
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value)); // Ordenação decrescente

        final genreIds = topGenres.take(3).map((e) => e.key).toList();
        final genreScores = {for (var g in topGenres.take(3)) g.key: g.value};

        // Fallback se o usuário só tiver negativado gêneros até agora
        if (genreIds.isEmpty) return <RecommendedMovie>[];

        // Criamos a string para o parâmetro with_genres separando por '|' (Operador OR do TMDB)
        final genresParam = genreIds.join('|');

        final recommendedMovies = await _discoverByGenres(
          endpoint: '/discover/movie',
          genresParam: genresParam,
          fallbackMediaType: MediaTypeEnum.movie,
          client: client,
        ).run();

        final recommendedSeries = await _discoverByGenres(
          endpoint: '/discover/tv',
          genresParam: genresParam,
          fallbackMediaType: MediaTypeEnum.tv,
          client: client,
        ).run();

        final apiTitles = [
          ...recommendedMovies.match(
              (falha) => throw falha, (movies) => movies),
          ...recommendedSeries.match(
              (falha) => throw falha, (series) => series),
        ];

        final userMoviesSnapshot = await _moviesStore.find(_db);
        final excludedIds = userMoviesSnapshot.map((s) => s.key).toSet();

        // Adicionar razão de recomendação baseada nos gêneros que coincidiram
        final recommendedWithReason = apiTitles
            .where(
          (title) => !excludedIds
              .contains('${title.mediaType.storageValue}:${title.id}'),
        )
            .map((movie) {
          final matchedGenres = movie.genreIds
              .where((g) => genreScores.containsKey(g.toString()))
              .map((g) => genreScores[g.toString()]!)
              .toList();

          String reason;
          if (matchedGenres.isNotEmpty) {
            final topScore = matchedGenres.reduce((a, b) => a > b ? a : b);
            final genreId =
                genreScores.entries.firstWhere((e) => e.value == topScore).key;
            reason = 'Porque você curte ${_getGenreName(genreId)}';
          } else {
            reason = 'Baseado nos seus gostos';
          }

          return RecommendedMovie.fromTrendingMovie(movie,
              recommendationReason: reason);
        }).toList();

        return recommendedWithReason;
      },
      (error, stack) => FalhaDesconhecida(
          msg: 'Erro no motor de recomendações: $error',
          erro: error,
          stack: stack),
    );
  }

  String _getGenreName(String genreId) {
    const genreNames = {
      '28': 'Ação',
      '12': 'Aventura',
      '16': 'Animação',
      '35': 'Comédia',
      '80': 'Crime',
      '99': 'Documentário',
      '18': 'Drama',
      '10751': 'Família',
      '14': 'Fantasia',
      '36': 'História',
      '27': 'Terror',
      '10402': 'Música',
      '9648': 'Mistério',
      '10749': 'Romance',
      '878': 'Ficção Científica',
      '10770': 'Filme para TV',
      '53': 'Suspense',
      '10752': 'Guerra',
      '37': 'Faroeste',
      '10759': 'Ação e Aventura',
      '10762': 'Infantil',
      '10763': 'Notícias',
      '10764': 'Reality',
      '10765': 'Ficção Científica e Fantasia',
      '10766': 'Soap',
      '10767': 'Talk',
      '10768': 'Guerra e Política',
    };
    return genreNames[genreId] ?? 'Gênero $genreId';
  }

  TaskEither<Falha, List<TrendingMovie>> _discoverByGenres({
    required String endpoint,
    required String genresParam,
    required MediaTypeEnum fallbackMediaType,
    required CachedFunctionalClient client,
  }) {
    return client
        .get(endpoint,
            params: {
              'language': 'pt-BR',
              'with_genres': genresParam,
              'sort_by': 'popularity.desc',
            },
            cacheTtl: const Duration(hours: 2))
        .map((json) {
      final results = json['results'] as List;
      return results
          .map((m) =>
              TrendingMovie.fromMap(m, fallbackMediaType: fallbackMediaType))
          .toList();
    });
  }
}

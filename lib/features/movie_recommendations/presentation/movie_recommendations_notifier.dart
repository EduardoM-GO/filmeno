import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/local_storage/sembast_provider.dart';
import '../../../core/network/network_providers.dart';
import '../data/recommendations_repository.dart';
import '../domain/recommended_movie.dart';

part 'movie_recommendations_notifier.g.dart';

@riverpod
class MovieRecommendationsNotifier extends _$MovieRecommendationsNotifier {
  @override
  Future<List<RecommendedMovie>> build() async {
    final clientFuture = ref.watch(cachedFunctionalClientProvider.future);
    final db = await ref.watch(sembastDatabaseProvider.future);

    final repository = RecommendationsRepository(clientFuture, db);
    final result = await repository.getRecommendedMovies().run();

    return result.match(
      (falha) => throw falha,
      (movies) => movies,
    );
  }

  /// Permite forçar uma atualização quando o usuário altera seus gostos na tela de detalhes
  void refresh() {
    state = const AsyncLoading();
    ref.invalidateSelf();
  }
}

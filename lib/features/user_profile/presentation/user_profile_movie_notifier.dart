import 'package:filmeno/features/user_profile/domain/movie_interaction_status_enum.dart';
import 'package:filmeno/features/movie_search/domain/enums/media_type_enum.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/local_storage/sembast_provider.dart';
import '../data/user_profile_repository.dart' show UserProfileRepository;
import '../domain/user_interaction_movie.dart';

part 'user_profile_movie_notifier.g.dart';

@riverpod
class UserProfileMovieNotifier extends _$UserProfileMovieNotifier {
  @override
  Stream<List<UserInteractionMovie>> build() async* {
    final db = await ref.watch(sembastDatabaseProvider.future);
    final repository = UserProfileRepository(db);

    yield* repository.watchMovies();
  }

  Future<void> updateStatus({
    required int mediaId,
    required MediaTypeEnum mediaType,
    required String title,
    required String posterPath,
    required List<int> genreIds,
    required MovieInteractionStatusEnum newStatus,
    double voteAverage = 0.0,
  }) async {
    final db = await ref.read(sembastDatabaseProvider.future);
    final repository = UserProfileRepository(db);

    if (newStatus == MovieInteractionStatusEnum.none) {
      await repository
          .deleteMovieInteraction('${mediaType.storageValue}:$mediaId')
          .run()
          .then((either) => either.match(
                (falha) => throw falha,
                (_) => null,
              ));
    } else {
      final interaction = UserInteractionMovie(
        id: mediaId,
        title: title,
        mediaType: mediaType,
        posterPath: posterPath,
        genreIds: genreIds,
        status: newStatus,
        updatedAt: DateTime.now(),
        voteAverage: voteAverage,
      );
      await repository
          .saveMovieInteraction(interaction)
          .run()
          .then((either) => either.match(
                (falha) => throw falha,
                (_) => null,
              ));
    }

    await _recalculateScores(repository);
  }

  Future<void> _recalculateScores(UserProfileRepository repository) async {
    final result = await repository.getAllInteractedMovies().run();
    final movies = result.match(
      (falha) => throw falha,
      (movies) => movies,
    );

    final Map<String, int> newScores = {};

    for (final movie in movies) {
      final int weight = movie.status.weight;

      for (final genreId in movie.genreIds) {
        final currentScore = newScores[genreId.toString()] ?? 0;

        newScores[genreId.toString()] = (currentScore + weight).clamp(-20, 20);
      }
    }

    await repository.saveGenreScores(newScores);
  }

  /// Força atualização da stream (útil para pull-to-refresh)
  void refresh() {
    ref.invalidateSelf();
  }
}

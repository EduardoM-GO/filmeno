import 'package:filmeno/features/movie_trending/domain/trending_movie.dart';

class RecommendedMovie extends TrendingMovie {
  final String recommendationReason;

  const RecommendedMovie({
    required super.id,
    required super.title,
    required super.posterPath,
    required super.mediaType,
    required super.voteAverage,
    required super.genreIds,
    required this.recommendationReason,
  });

  factory RecommendedMovie.fromTrendingMovie(
    TrendingMovie movie, {
    required String recommendationReason,
  }) {
    return RecommendedMovie(
      id: movie.id,
      title: movie.title,
      posterPath: movie.posterPath,
      mediaType: movie.mediaType,
      voteAverage: movie.voteAverage,
      genreIds: movie.genreIds,
      recommendationReason: recommendationReason,
    );
  }
}

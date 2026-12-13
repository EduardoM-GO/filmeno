import 'package:filmeno/features/movie_search/domain/enums/media_type_enum.dart';
import 'package:filmeno/shared/models/base_media_item.dart';

class TrendingMovie extends BaseMediaItem {
  const TrendingMovie({
    required super.id,
    required super.title,
    required super.posterPath,
    required super.mediaType,
    required super.voteAverage,
    required super.genreIds,
  });

  factory TrendingMovie.fromMap(
    Map<String, dynamic> map, {
    MediaTypeEnum fallbackMediaType = MediaTypeEnum.unknown,
  }) {
    final base = BaseMediaItem.createFromTrendingMap(map,
        fallbackMediaType: fallbackMediaType);
    return TrendingMovie(
      id: base.id,
      title: base.title,
      posterPath: base.posterPath,
      mediaType: base.mediaType,
      voteAverage: base.voteAverage,
      genreIds: base.genreIds,
    );
  }
}

import 'package:filmeno/features/movie_search/domain/enums/media_type_enum.dart';

class BaseMediaItem {
  final int id;
  final String title;
  final String posterPath;
  final MediaTypeEnum mediaType;
  final double voteAverage;
  final List<int> genreIds;

  const BaseMediaItem({
    required this.id,
    required this.title,
    required this.posterPath,
    required this.mediaType,
    required this.voteAverage,
    this.genreIds = const [],
  });

  static BaseMediaItem createFromTrendingMap(
    Map<String, dynamic> map, {
    MediaTypeEnum fallbackMediaType = MediaTypeEnum.unknown,
  }) {
    final parsedMediaType =
        MediaTypeEnum.fromString(map['media_type'] as String?);
    final mediaType =
        parsedMediaType.isSupported ? parsedMediaType : fallbackMediaType;

    return BaseMediaItem(
      id: map['id'] ?? 0,
      title: map['title'] ?? map['name'] ?? '',
      posterPath: map['poster_path'] ?? '',
      mediaType: mediaType,
      voteAverage: (map['vote_average'] as num?)?.toDouble() ?? 0.0,
      genreIds: List<int>.from(map['genre_ids'] ?? []),
    );
  }

  static BaseMediaItem createFromSearchMap(Map<String, dynamic> map) {
    return BaseMediaItem(
      id: map['id'] ?? 0,
      title: map['title'] ?? map['name'] ?? 'Sem título',
      posterPath: map['poster_path'] ?? '',
      mediaType: MediaTypeEnum.fromString(map['media_type']),
      voteAverage: (map['vote_average'] as num?)?.toDouble() ?? 0.0,
      genreIds: List<int>.from(map['genre_ids'] ?? []),
    );
  }
}

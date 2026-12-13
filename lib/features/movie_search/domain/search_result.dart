import 'package:filmeno/shared/models/base_media_item.dart';

class SearchResult extends BaseMediaItem {
  const SearchResult({
    required super.id,
    required super.title,
    required super.posterPath,
    required super.mediaType,
    required super.voteAverage,
    required super.genreIds,
  });

  factory SearchResult.fromMap(Map<String, dynamic> map) {
    final base = BaseMediaItem.createFromSearchMap(map);
    return SearchResult(
      id: base.id,
      title: base.title,
      posterPath: base.posterPath,
      mediaType: base.mediaType,
      voteAverage: base.voteAverage,
      genreIds: base.genreIds,
    );
  }
}

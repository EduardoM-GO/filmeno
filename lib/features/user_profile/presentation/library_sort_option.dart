import 'package:material_ui/material_ui.dart';

enum LibrarySortOption {
  dateAdded,
  popularity,
  rating;

  String get label => switch (this) {
        LibrarySortOption.dateAdded => 'Adicionados recentemente',
        LibrarySortOption.popularity => 'Popularidade',
        LibrarySortOption.rating => 'Avaliação',
      };

  IconData get icon => switch (this) {
        LibrarySortOption.dateAdded => Icons.access_time,
        LibrarySortOption.popularity => Icons.trending_up,
        LibrarySortOption.rating => Icons.star,
      };
}

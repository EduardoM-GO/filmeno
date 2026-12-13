import 'package:filmeno/core/ui_kit/widgets/app_error_state_widget.dart';
import 'package:filmeno/core/ui_kit/widgets/app_loading_state_widget.dart';
import 'package:filmeno/core/ui_kit/widgets/cinema_empty_widget.dart';
import 'package:filmeno/features/user_profile/domain/movie_interaction_status_enum.dart';
import 'package:filmeno/features/user_profile/domain/user_interaction_movie.dart';
import 'package:filmeno/features/user_profile/presentation/widgets/watchlist_movie_list_widget.dart';
import 'package:filmeno/features/movie_search/domain/enums/media_type_filter_enum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class LibraryListWidget extends ConsumerWidget {
  final AsyncValue<List<UserInteractionMovie>> interactionsAsync;
  final ValueNotifier<MovieInteractionStatusEnum?> selectedFilter;
  final ValueNotifier<MediaTypeFilterEnum> selectedMediaFilter;
  final ValueNotifier<String> searchQuery;
  final ValueNotifier<LibrarySortOption> sortOption;
  final VoidCallback onRefresh;

  const LibraryListWidget({
    super.key,
    required this.interactionsAsync,
    required this.selectedFilter,
    required this.selectedMediaFilter,
    required this.searchQuery,
    required this.sortOption,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: interactionsAsync.when(
        data: (allInteractions) {
          var filteredMovies = allInteractions.where((interaction) {
            final matchesStatus = selectedFilter.value == null ||
                interaction.status == selectedFilter.value;
            final matchesMedia =
                selectedMediaFilter.value.matches(interaction.mediaType);
            final matchesSearch = searchQuery.value.isEmpty ||
                interaction.title
                    .toLowerCase()
                    .contains(searchQuery.value.toLowerCase());

            return matchesStatus && matchesMedia && matchesSearch;
          }).toList();

          // Ordenação
          filteredMovies.sort((a, b) {
            final option = sortOption.value;
            if (option == LibrarySortOption.dateAdded) {
              return b.updatedAt.compareTo(a.updatedAt);
            } else if (option == LibrarySortOption.popularity) {
              return b.voteAverage.compareTo(a.voteAverage);
            } else {
              return b.voteAverage.compareTo(a.voteAverage);
            }
          });

          if (filteredMovies.isEmpty) {
            return _buildEmptyState(selectedFilter.value);
          }

          return WatchlistMovieListWidget(movies: filteredMovies);
        },
        loading: () =>
            const AppLoadingStateWidget(label: 'Abrindo sua biblioteca...'),
        error: (err, __) => AppErrorStateWidget(error: err),
      ),
    );
  }

  Widget _buildEmptyState(MovieInteractionStatusEnum? status) {
    switch (status) {
      case MovieInteractionStatusEnum.watchlist:
        return const CinemaEmptyWidget(
          icon: Icons.bookmark_outline,
          title: 'Sua estante está vazia',
          message:
              'Nenhum título salvo para assistir depois. Explore o app e adicione estreias!',
        );
      case MovieInteractionStatusEnum.like:
        return const CinemaEmptyWidget(
          icon: Icons.thumb_up_outlined,
          title: 'Nenhum joinha por aqui',
          message:
              'Marque os títulos que curtiu para treinar o seu motor de recomendações!',
        );
      case MovieInteractionStatusEnum.favorite:
        return const CinemaEmptyWidget(
          icon: Icons.favorite_border,
          title: 'Cadê os títulos do peito?',
          message:
              'Selecione os seus favoritos absolutos para ganhar indicações cirúrgicas.',
        );
      case MovieInteractionStatusEnum.dislike:
        return const CinemaEmptyWidget(
          icon: Icons.thumb_down_outlined,
          title: 'Lista limpa!',
          message: 'Você ainda não negativou nenhum título. Excelente!',
        );
      case null:
        return const CinemaEmptyWidget(
          icon: Icons.movie_filter_outlined,
          title: 'Nenhum título encontrado',
          message: 'Selecione um filtro para ver os títulos correspondentes.',
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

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

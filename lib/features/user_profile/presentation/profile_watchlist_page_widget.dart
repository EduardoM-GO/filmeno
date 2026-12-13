import 'package:filmeno/core/ui_kit/widgets/app_page_shell_widget.dart';
import 'package:filmeno/core/ui_kit/widgets/media_type_filter_bar_widget.dart';
import 'package:filmeno/features/movie_search/domain/enums/media_type_filter_enum.dart';
import 'package:filmeno/features/movie_search/presentation/widgets/movie_search_anchor_widget.dart';
import 'package:filmeno/features/user_profile/domain/movie_interaction_status_enum.dart';
import 'package:filmeno/features/user_profile/presentation/user_profile_movie_notifier.dart';
import 'package:filmeno/features/user_profile/presentation/widgets/library_list_widget.dart';
import 'package:filmeno/features/user_profile/presentation/widgets/watchlist_filter_bar_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ProfileWatchlistPageWidget extends HookConsumerWidget {
  const ProfileWatchlistPageWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interactionsAsync = ref.watch(userProfileMovieProvider);

    final selectedFilter = useState<MovieInteractionStatusEnum?>(null);
    final selectedMediaFilter = useState(MediaTypeFilterEnum.all);
    final searchQuery = useState<String>('');
    final sortOption = useState(LibrarySortOption.dateAdded);
    final showSearch = useState(false);

    return AppPageShellWidget(
      title: 'Biblioteca',
      subtitle: 'Seu histórico afetivo de filmes e séries',
      actions: [
        IconButton(
          icon: Icon(showSearch.value ? Icons.close : Icons.search),
          onPressed: () => showSearch.value = !showSearch.value,
          tooltip: showSearch.value ? 'Fechar busca' : 'Buscar na biblioteca',
        ),
        const MovieSearchAnchorWidget(),
      ],
      body: Column(
        children: [
          if (showSearch.value)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Buscar título...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => searchQuery.value = '',
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                onChanged: (value) => searchQuery.value = value,
              ),
            ),
          WatchlistFilterBarWidget(selectedFilter: selectedFilter),
          MediaTypeFilterBarWidget(
            selectedFilter: selectedMediaFilter,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Text('Ordenar:', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(width: 8),
                PopupMenuButton<LibrarySortOption>(
                  initialValue: sortOption.value,
                  onSelected: (value) => sortOption.value = value,
                  itemBuilder: (context) => LibrarySortOption.values
                      .map(
                        (option) => PopupMenuItem(
                          value: option,
                          child: Row(
                            children: [
                              Icon(option.icon, size: 20),
                              const SizedBox(width: 8),
                              Text(option.label),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  child: Row(
                    children: [
                      Icon(sortOption.value.icon, size: 20),
                      const SizedBox(width: 4),
                      Text(sortOption.value.label),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_drop_down, size: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: LibraryListWidget(
              interactionsAsync: interactionsAsync,
              selectedFilter: selectedFilter,
              selectedMediaFilter: selectedMediaFilter,
              searchQuery: searchQuery,
              sortOption: sortOption,
              onRefresh: () =>
                  ref.read(userProfileMovieProvider.notifier).refresh(),
            ),
          ),
        ],
      ),
    );
  }
}

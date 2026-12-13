import 'package:filmeno/core/network/api_config.dart';
import 'package:filmeno/features/movie_details/presentation/movie_details_page_widget.dart';
import 'package:filmeno/features/movie_recommendations/domain/recommended_movie.dart';
import 'package:filmeno/features/movie_trending/presentation/widgets/poster_gradient_widget.dart';
import 'package:filmeno/features/movie_trending/presentation/widgets/rating_badge_widget.dart';
import 'package:animations/animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class RecommendedMovieCardWidget extends StatelessWidget {
  final RecommendedMovie movie;

  const RecommendedMovieCardWidget({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = movie.posterPath.isEmpty
        ? null
        : '${ApiConfig.baseImageUrl}w500${movie.posterPath}';

    return OpenContainer(
      transitionType: ContainerTransitionType.fadeThrough,
      closedColor: Colors.transparent,
      closedElevation: 0,
      openBuilder: (context, _) => MovieDetailsPageWidget(
        mediaId: movie.id,
        mediaType: movie.mediaType,
      ),
      closedBuilder: (context, openContainer) => InkWell(
        onTap: openContainer,
        borderRadius: BorderRadius.circular(8),
        child: Card(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: '${movie.mediaType.storageValue}-poster-${movie.id}',
                child: imageUrl == null
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        child: Icon(
                          Icons.movie_creation_outlined,
                          size: 40,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => DecoratedBox(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                        errorWidget: (context, url, error) => DecoratedBox(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                          ),
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
              ),
              const PosterGradientWidget(),
              Positioned(
                top: 10,
                right: 10,
                child: RatingBadgeWidget(voteAverage: movie.voteAverage),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        shadows: const [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    _RecommendationReasonBadge(
                        reason: movie.recommendationReason),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendationReasonBadge extends StatelessWidget {
  final String reason;

  const _RecommendationReasonBadge({required this.reason});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.psychology_outlined,
            size: 12,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              reason,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

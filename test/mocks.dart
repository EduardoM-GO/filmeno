import 'package:filmeno/core/network/cached_functional_client.dart';
import 'package:filmeno/core/network/functional_client.dart';
import 'package:filmeno/core/network/network_providers.dart';
import 'package:filmeno/core/network/cache_repository.dart';
import 'package:filmeno/features/movie_trending/data/trending_repository.dart';
import 'package:filmeno/features/movie_trending/domain/trending_movie.dart';
import 'package:filmeno/features/movie_search/domain/enums/media_type_enum.dart';
import 'package:filmeno/features/movie_search/data/search_repository.dart';
import 'package:filmeno/features/movie_search/domain/search_result.dart';
import 'package:filmeno/features/movie_details/data/movie_details_repository.dart';
import 'package:filmeno/features/movie_details/domain/movie_details.dart';
import 'package:filmeno/features/movie_details/domain/watch_provider.dart';
import 'package:filmeno/features/movie_recommendations/data/recommendations_repository.dart';
import 'package:filmeno/features/movie_recommendations/domain/recommended_movie.dart';
import 'package:filmeno/features/user_profile/data/user_profile_repository.dart';
import 'package:filmeno/features/user_profile/domain/user_interaction_movie.dart';
import 'package:filmeno/features/user_profile/domain/movie_interaction_status_enum.dart';
import 'package:filmeno/shared/exceptions/falha.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sembast/sembast.dart';

// Mocks for FunctionalClient and related
class _MockFunctionalClient extends Mock implements FunctionalClient {}

class _MockCachedFunctionalClient extends Mock implements CachedFunctionalClient {}

class _MockTrendingRepository extends Mock implements TrendingRepository {}

class _MockSearchRepository extends Mock implements SearchRepository {}

class _MockMovieDetailsRepository extends Mock implements MovieDetailsRepository {}

class _MockRecommendationsRepository extends Mock implements RecommendationsRepository {}

class _MockUserProfileRepository extends Mock implements UserProfileRepository {}

class _MockCacheRepository extends Mock implements CacheRepository {}

// Mock for Sembast Database
class _MockDatabase extends Mock implements Database {}

// Helper to create TaskEither.right
TaskEither<Falha, T> _right<T>(T value) => TaskEither.right(value);

// Helper to create TaskEither.left
TaskEither<Falha, T> _left<T>(Falha falha) => TaskEither.left(falha);

// Register fallback values
void registerTestFallbacks() {
  registerFallbackValue(<String, String>{});
  registerFallbackValue(Duration.zero);
  registerFallbackValue(<String, dynamic>{});
  registerFallbackValue(Uri());
}
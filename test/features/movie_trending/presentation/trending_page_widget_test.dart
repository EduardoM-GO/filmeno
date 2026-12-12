import 'package:filmeno/core/ui_kit/widgets/app_error_state_widget.dart';
import 'package:filmeno/core/ui_kit/widgets/app_loading_state_widget.dart';
import 'package:filmeno/core/ui_kit/widgets/app_page_shell_widget.dart';
import 'package:filmeno/core/ui_kit/widgets/cinema_empty_widget.dart';
import 'package:filmeno/core/ui_kit/widgets/media_type_filter_bar_widget.dart';
import 'package:filmeno/features/movie_recommendations/presentation/movie_recommendations_notifier.dart';
import 'package:filmeno/features/movie_search/domain/enums/media_type_filter_enum.dart';
import 'package:filmeno/features/movie_search/presentation/widgets/movie_search_anchor_widget.dart';
import 'package:filmeno/features/movie_trending/presentation/trending_page_widget.dart';
import 'package:filmeno/features/movie_trending/presentation/trending_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  group('TrendingPageWidget', () {
    late ProviderContainer container;
    late _MockTrendingRepository mockRepository;

    setUp(() {
      mockRepository = _MockTrendingRepository();
      container = ProviderContainer(
        overrides: [
          trendingRepositoryProvider.overrideWithValue(mockRepository),
        ],
      );
    });

    tearDown(() => container.dispose());

    testWidgets('Deve mostrar loading inicial', (tester) async {
      when(() => mockRepository.getTrendingMovies(page: 1))
          .thenAnswer((_) async => Right([]));

      await tester.pumpWidget(
        ProviderScope(
          parent: container,
          child: const MaterialApp(home: TrendingPageWidget()),
        ),
      );

      expect(find.byType(AppLoadingStateWidget), findsOneWidget);
    });

    testWidgets('Deve mostrar grid com filmes quando carrega com sucesso', (tester) async {
      final movies = [
        TrendingMovie(id: 1, title: 'Filme 1', posterPath: '/1.jpg', mediaType: MediaTypeEnum.movie, voteAverage: 8.0),
        TrendingMovie(id: 2, title: 'Filme 2', posterPath: '/2.jpg', mediaType: MediaTypeEnum.tv, voteAverage: 7.5),
      ];
      when(() => mockRepository.getTrendingMovies(page: 1))
          .thenAnswer((_) async => Right(movies));

      await tester.pumpWidget(
        ProviderScope(
          parent: container,
          child: const MaterialApp(home: TrendingPageWidget()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AppLoadingStateWidget), findsNothing);
      expect(find.text('Filme 1'), findsOneWidget);
      expect(find.text('Filme 2'), findsOneWidget);
    });

    testWidgets('Deve mostrar estado vazio quando não há filmes', (tester) async {
      when(() => mockRepository.getTrendingMovies(page: 1))
          .thenAnswer((_) async => Right([]));

      await tester.pumpWidget(
        ProviderScope(
          parent: container,
          child: const MaterialApp(home: TrendingPageWidget()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(CinemaEmptyWidget), findsOneWidget);
      expect(find.text('Nada em cartaz por aqui'), findsOneWidget);
    });

    testWidgets('Deve mostrar erro quando repository falha', (tester) async {
      when(() => mockRepository.getTrendingMovies(page: 1))
          .thenAnswer((_) async => Left(FalhaRede(msg: 'Erro de rede', erro: Exception('net'), stack: StackTrace.current)));

      await tester.pumpWidget(
        ProviderScope(
          parent: container,
          child: const MaterialApp(home: TrendingPageWidget()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AppErrorStateWidget), findsOneWidget);
      expect(find.text('Erro de rede'), findsOneWidget);
    });

    testWidgets('Deve filtrar por tipo de mídia', (tester) async {
      final movies = [
        TrendingMovie(id: 1, title: 'Filme', posterPath: '/1.jpg', mediaType: MediaTypeEnum.movie, voteAverage: 8.0),
        TrendingMovie(id: 2, title: 'Serie', posterPath: '/2.jpg', mediaType: MediaTypeEnum.tv, voteAverage: 7.5),
      ];
      when(() => mockRepository.getTrendingMovies(page: 1))
          .thenAnswer((_) async => Right(movies));

      await tester.pumpWidget(
        ProviderScope(
          parent: container,
          child: const MaterialApp(home: TrendingPageWidget()),
        ),
      );

      await tester.pumpAndSettle();

      // Clicar no filtro de séries
      await tester.tap(find.text('Séries'));
      await tester.pumpAndSettle();

      expect(find.text('Filme'), findsNothing);
      expect(find.text('Serie'), findsOneWidget);
    });
  });
}
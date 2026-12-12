import 'package:filmeno/core/network/functional_client.dart';
import 'package:filmeno/core/network/network_providers.dart';
import 'package:filmeno/features/movie_trending/data/trending_repository.dart';
import 'package:filmeno/features/movie_trending/domain/trending_movie.dart';
import 'package:filmeno/features/movie_search/domain/enums/media_type_enum.dart';
import 'package:filmeno/shared/exceptions/falha.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

final class _MockHttpClient extends Mock implements http.Client {}

final class _MockFunctionalClient extends Mock implements FunctionalClient {}

TaskEither<Falha, Map<String, dynamic>> _rightMap(Map<String, dynamic> value) =>
    TaskEither.right(value);

TaskEither<Falha, Map<String, dynamic>> _leftFalha(Falha falha) =>
    TaskEither.left(falha);

void main() {
  late ProviderContainer container;
  late _MockFunctionalClient mockClient;

  setUp(() {
    mockClient = _MockFunctionalClient();
    container = ProviderContainer(
      overrides: [
        functionalClientProvider.overrideWithValue(mockClient),
      ],
    );
    registerFallbackValue(<String, String>{});
  });

  tearDown(() => container.dispose());

  group('TrendingRepository', () {
    test('Deve retornar lista de filmes quando a API retorna sucesso', () async {
      // Arrange
      final response = {
        'results': [
          {
            'id': 1,
            'title': 'Filme Teste',
            'poster_path': '/path.jpg',
            'media_type': 'movie',
            'vote_average': 8.5,
          },
          {
            'id': 2,
            'name': 'Serie Teste',
            'poster_path': '/path2.jpg',
            'media_type': 'tv',
            'vote_average': 7.0,
          },
        ],
      };

      when(() => mockClient.get(any(), params: any(named: 'params')))
          .thenAnswer((_) => _rightMap(response));

      // Act
      final repository = container.read(trendingRepositoryProvider);
      final result = await repository.getTrendingMovies(page: 1).run();

      // Assert
      expect(result.isRight(), true);
      result.match(
        (falha) => fail('Não deveria falhar: ${falha.mensagem}'),
        (movies) {
          expect(movies.length, 2);
          expect(movies[0].id, 1);
          expect(movies[0].title, 'Filme Teste');
          expect(movies[0].mediaType, MediaTypeEnum.movie);
          expect(movies[1].id, 2);
          expect(movies[1].title, 'Serie Teste');
          expect(movies[1].mediaType, MediaTypeEnum.tv);
        },
      );
    });

    test('Deve filtrar tipos de mídia não suportados', () async {
      // Arrange
      final response = {
        'results': [
          {
            'id': 1,
            'title': 'Filme Válido',
            'poster_path': '/path.jpg',
            'media_type': 'movie',
            'vote_average': 8.5,
          },
          {
            'id': 2,
            'title': 'Tipo Desconhecido',
            'poster_path': '/path2.jpg',
            'media_type': 'person',
            'vote_average': 7.0,
          },
        ],
      };

      when(() => mockClient.get(any(), params: any(named: 'params')))
          .thenAnswer((_) => _rightMap(response));

      // Act
      final repository = container.read(trendingRepositoryProvider);
      final result = await repository.getTrendingMovies(page: 1).run();

      // Assert
      expect(result.isRight(), true);
      result.match(
        (falha) => fail('Não deveria falhar'),
        (movies) {
          expect(movies.length, 1);
          expect(movies[0].id, 1);
          expect(movies[0].mediaType, MediaTypeEnum.movie);
        },
      );
    });

    test('Deve retornar FalhaRede quando o cliente falha', () async {
      // Arrange
      when(() => mockClient.get(any(), params: any(named: 'params')))
          .thenAnswer((_) => _leftFalha(FalhaRede(msg: 'Erro de conexão', erro: Exception('network'), stack: StackTrace.current)));

      // Act
      final repository = container.read(trendingRepositoryProvider);
      final result = await repository.getTrendingMovies(page: 1).run();

      // Assert
      expect(result.isLeft(), true);
      result.match(
        (falha) => expect(falha, isA<FalhaRede>()),
        (_) => fail('Deveria ser erro'),
      );
    });

    test('Deve passar parâmetros corretos para a API', () async {
      // Arrange
      when(() => mockClient.get(any(), params: any(named: 'params')))
          .thenAnswer((_) => _rightMap({'results': []}));

      // Act
      final repository = container.read(trendingRepositoryProvider);
      await repository.getTrendingMovies(page: 3).run();

      // Assert
      verify(() => mockClient.get('/trending/all/day', params: {
        'language': 'pt-BR',
        'page': '3',
      })).called(1);
    });
  });
}
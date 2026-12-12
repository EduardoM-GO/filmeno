import 'package:fpdart/fpdart.dart';
import 'package:sembast/sembast.dart';

import '../../../shared/exceptions/falha.dart';

class CacheRepository {
  final Database _db;

  final _cacheStore = stringMapStoreFactory.store('api_cache');

  CacheRepository(this._db);

  /// Salva uma resposta da API no cache
  TaskEither<Falha, Unit> setCache(String key, Map<String, dynamic> data, {Duration? ttl}) {
    return TaskEither.tryCatch(
      () async {
        final expiresAt = ttl != null
            ? DateTime.now().add(ttl).toIso8601String()
            : null;
        await _cacheStore.record(key).put(_db, {
          'data': data,
          'cached_at': DateTime.now().toIso8601String(),
          'expires_at': expiresAt,
        });
        return unit;
      },
      (error, stack) => FalhaNoBancoDeDados(
        msg: 'Erro ao salvar cache: $error',
        erro: error,
        stack: stack,
      ),
    );
  }

  /// Recupera uma resposta do cache
  TaskEither<Falha, Map<String, dynamic>?> getCache(String key) {
    return TaskEither.tryCatch(
      () async {
        final snapshot = await _cacheStore.record(key).get(_db);
        if (snapshot == null) {
          return null;
        }

        // Verificar expiração
        final expiresAtStr = snapshot['expires_at'] as String?;
        if (expiresAtStr != null) {
          final expiresAt = DateTime.parse(expiresAtStr);
          if (DateTime.now().isAfter(expiresAt)) {
            // Cache expirado, remover
            await _cacheStore.record(key).delete(_db);
            return null;
          }
        }

        return snapshot['data'] as Map<String, dynamic>;
      },
      (error, stack) => FalhaNoBancoDeDados(
        msg: 'Erro ao buscar cache: $error',
        erro: error,
        stack: stack,
      ),
    );
  }

  /// Remove uma entrada do cache
  TaskEither<Falha, Unit> removeCache(String key) {
    return TaskEither.tryCatch(
      () async {
        await _cacheStore.record(key).delete(_db);
        return unit;
      },
      (error, stack) => FalhaNoBancoDeDados(
        msg: 'Erro ao remover cache: $error',
        erro: error,
        stack: stack,
      ),
    );
  }

  /// Limpa todo o cache
  TaskEither<Falha, Unit> clearCache() {
    return TaskEither.tryCatch(
      () async {
        await _cacheStore.drop(_db);
        return unit;
      },
      (error, stack) => FalhaNoBancoDeDados(
        msg: 'Erro ao limpar cache: $error',
        erro: error,
        stack: stack,
      ),
    );
  }
}
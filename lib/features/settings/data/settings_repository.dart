import 'package:fpdart/fpdart.dart';
import 'package:sembast/sembast.dart';

import '../../../shared/exceptions/falha.dart';
import '../domain/app_settings.dart';

class SettingsRepository {
  final Database _db;
  final _store = intMapStoreFactory.store('app_settings');
  final int _key = 1;

  SettingsRepository(this._db);

  TaskEither<Falha, AppSettings> getSettings() {
    return TaskEither.tryCatch(
      () async {
        final snapshot = await _store.record(_key).get(_db);
        if (snapshot == null) {
          return const AppSettings();
        }
        return AppSettings.fromMap(snapshot);
      },
      (error, stack) => FalhaNoBancoDeDados(
        msg: 'Erro ao buscar configurações: $error',
        erro: error,
        stack: stack,
      ),
    );
  }

  TaskEither<Falha, Unit> saveSettings(AppSettings settings) {
    return TaskEither.tryCatch(
      () async {
        await _store.record(_key).put(_db, settings.toMap());
        return unit;
      },
      (error, stack) => FalhaNoBancoDeDados(
        msg: 'Erro ao salvar configurações: $error',
        erro: error,
        stack: stack,
      ),
    );
  }
}

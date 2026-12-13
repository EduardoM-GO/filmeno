import 'package:filmeno/core/local_storage/sembast_provider.dart';
import 'package:filmeno/core/network/network_providers.dart';
import 'package:filmeno/features/settings/data/settings_repository.dart';
import 'package:filmeno/features/settings/domain/app_settings.dart';
import 'package:flutter/painting.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_notifier.g.dart';

@riverpod
class SettingsNotifier extends _$SettingsNotifier {
  @override
  Future<AppSettings> build() async {
    final db = await ref.watch(sembastDatabaseProvider.future);
    final repository = SettingsRepository(db);
    final result = await repository.getSettings().run();
    return result.match(
      (falha) => throw Exception(falha.mensagem),
      (settings) => settings,
    );
  }

  Future<void> updateThemeMode(ThemeModeOption themeMode) async {
    final db = await ref.read(sembastDatabaseProvider.future);
    final repository = SettingsRepository(db);
    final newSettings = state.value!.copyWith(themeMode: themeMode);
    final result = await repository.saveSettings(newSettings).run();
    result.match(
      (falha) => throw Exception(falha.mensagem),
      (_) => state = AsyncData(newSettings),
    );
  }

  Future<void> updateLanguage(LanguageOption language) async {
    final db = await ref.read(sembastDatabaseProvider.future);
    final repository = SettingsRepository(db);
    final newSettings = state.value!.copyWith(language: language);
    final result = await repository.saveSettings(newSettings).run();
    result.match(
      (falha) => throw Exception(falha.mensagem),
      (_) => state = AsyncData(newSettings),
    );
  }

  Future<void> updateAnalytics(bool enabled) async {
    final db = await ref.read(sembastDatabaseProvider.future);
    final repository = SettingsRepository(db);
    final newSettings = state.value!.copyWith(enableAnalytics: enabled);
    final result = await repository.saveSettings(newSettings).run();
    result.match(
      (falha) => throw Exception(falha.mensagem),
      (_) => state = AsyncData(newSettings),
    );
  }

  Future<void> clearCache() async {
    final cacheRepository = await ref.read(cacheRepositoryProvider.future);
    final result = await cacheRepository.clearCache().run();
    result.match(
      (falha) => throw Exception(falha.mensagem),
      (_) {
        PaintingBinding.instance.imageCache.clear();
        PaintingBinding.instance.imageCache.clearLiveImages();
      },
    );
  }
}

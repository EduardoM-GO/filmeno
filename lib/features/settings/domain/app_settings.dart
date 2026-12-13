import 'package:material_ui/material_ui.dart';

enum ThemeModeOption {
  system,
  light,
  dark;

  String get label => switch (this) {
        ThemeModeOption.system => 'Sistema',
        ThemeModeOption.light => 'Claro',
        ThemeModeOption.dark => 'Escuro',
      };

  ThemeMode get themeMode => switch (this) {
        ThemeModeOption.system => ThemeMode.system,
        ThemeModeOption.light => ThemeMode.light,
        ThemeModeOption.dark => ThemeMode.dark,
      };
}

enum LanguageOption {
  portuguese,
  english;

  String get label => switch (this) {
        LanguageOption.portuguese => 'Português',
        LanguageOption.english => 'English',
      };

  Locale get locale => switch (this) {
        LanguageOption.portuguese => const Locale('pt', 'BR'),
        LanguageOption.english => const Locale('en', 'US'),
      };
}

class AppSettings {
  final ThemeModeOption themeMode;
  final LanguageOption language;
  final bool enableAnalytics;

  const AppSettings({
    this.themeMode = ThemeModeOption.system,
    this.language = LanguageOption.portuguese,
    this.enableAnalytics = false,
  });

  AppSettings copyWith({
    ThemeModeOption? themeMode,
    LanguageOption? language,
    bool? enableAnalytics,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      enableAnalytics: enableAnalytics ?? this.enableAnalytics,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'theme_mode': themeMode.name,
      'language': language.name,
      'enable_analytics': enableAnalytics,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      themeMode: ThemeModeOption.values.firstWhere(
        (e) => e.name == map['theme_mode'],
        orElse: () => ThemeModeOption.system,
      ),
      language: LanguageOption.values.firstWhere(
        (e) => e.name == map['language'],
        orElse: () => LanguageOption.portuguese,
      ),
      enableAnalytics: map['enable_analytics'] ?? false,
    );
  }
}

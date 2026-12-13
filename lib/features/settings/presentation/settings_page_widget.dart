import 'package:filmeno/core/ui_kit/widgets/app_error_state_widget.dart';
import 'package:filmeno/core/ui_kit/widgets/app_loading_state_widget.dart';
import 'package:filmeno/core/ui_kit/widgets/app_page_shell_widget.dart';
import 'package:filmeno/features/settings/domain/app_settings.dart';
import 'package:filmeno/features/settings/presentation/settings_notifier.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class SettingsPageWidget extends HookConsumerWidget {
  const SettingsPageWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    return AppPageShellWidget(
      title: 'Configurações',
      subtitle: 'Personalize sua experiência',
      body: settingsAsync.when(
        data: (settings) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSection(
              context,
              title: 'Aparência',
              children: [
                _buildThemeSelector(context, ref, settings),
                const Divider(height: 32),
                _buildLanguageSelector(context, ref, settings),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: 'Privacidade e Dados',
              children: [
                _buildAnalyticsToggle(context, ref, settings),
                const Divider(height: 16),
                _buildClearCacheButton(context, ref),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(
              context,
              title: 'Sobre',
              children: [
                _buildVersionInfo(context),
                const Divider(height: 16),
                _buildAttributionButton(context),
              ],
            ),
          ],
        ),
        loading: () =>
            const AppLoadingStateWidget(label: 'Carregando configurações...'),
        error: (err, _) => AppErrorStateWidget(error: err),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildThemeSelector(
      BuildContext context, WidgetRef ref, AppSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tema', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        SegmentedButton<ThemeModeOption>(
          segments: ThemeModeOption.values.map((mode) {
            return ButtonSegment<ThemeModeOption>(
              value: mode,
              label: Text(mode.label),
              icon: Icon(_getThemeIcon(mode)),
            );
          }).toList(),
          selected: {settings.themeMode},
          onSelectionChanged: (selection) {
            ref
                .read(settingsProvider.notifier)
                .updateThemeMode(selection.first);
          },
        ),
      ],
    );
  }

  IconData _getThemeIcon(ThemeModeOption mode) => switch (mode) {
        ThemeModeOption.system => Icons.brightness_auto,
        ThemeModeOption.light => Icons.light_mode,
        ThemeModeOption.dark => Icons.dark_mode,
      };

  Widget _buildLanguageSelector(
      BuildContext context, WidgetRef ref, AppSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Idioma', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        SegmentedButton<LanguageOption>(
          segments: LanguageOption.values.map((lang) {
            return ButtonSegment<LanguageOption>(
              value: lang,
              label: Text(lang.label),
            );
          }).toList(),
          selected: {settings.language},
          onSelectionChanged: (selection) {
            ref.read(settingsProvider.notifier).updateLanguage(selection.first);
          },
        ),
      ],
    );
  }

  Widget _buildAnalyticsToggle(
      BuildContext context, WidgetRef ref, AppSettings settings) {
    return SwitchListTile(
      title: const Text('Dados de uso anônimos'),
      subtitle:
          const Text('Ajude a melhorar o app enviando estatísticas anônimas'),
      value: settings.enableAnalytics,
      onChanged: (value) =>
          ref.read(settingsProvider.notifier).updateAnalytics(value),
    );
  }

  Widget _buildClearCacheButton(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: const Icon(Icons.delete_sweep_outlined),
      title: const Text('Limpar cache'),
      subtitle: const Text('Remove imagens e dados temporários'),
      onTap: () => _showClearCacheDialog(context, ref),
    );
  }

  void _showClearCacheDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar cache?'),
        content: const Text(
            'Isso removerá imagens em cache e dados temporários. Suas preferências e biblioteca não serão afetadas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(settingsProvider.notifier).clearCache();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache limpo com sucesso')),
              );
            },
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
  }

  Widget _buildVersionInfo(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.info_outline),
      title: const Text('Versão do app'),
      subtitle: const Text('1.0.0+1'),
    );
  }

  Widget _buildAttributionButton(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.movie_outlined),
      title: const Text('Dados do TMDB'),
      subtitle: const Text('Ver atribuição e licença'),
      onTap: () => _showAttributionDialog(context),
    );
  }

  void _showAttributionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Atribuição TMDB'),
        content: const SingleChildScrollView(
          child: Text(
            'Este aplicativo usa dados da API do The Movie Database (TMDB), '
            'mas não é endossado ou certificado pelo TMDB.\n\n'
            'Dados © TMDB. Disponível em https://www.themoviedb.org/documentation/api\n\n'
            'Ícones: Material Design Icons\n'
            'Fontes: Google Fonts',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}

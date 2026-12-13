import 'package:material_ui/material_ui.dart';

final class AppLoadingStateWidget extends StatelessWidget {
  final String label;

  const AppLoadingStateWidget({
    super.key,
    this.label = 'Carregando sessão...',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(strokeWidth: 3),
          const SizedBox(height: 16),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

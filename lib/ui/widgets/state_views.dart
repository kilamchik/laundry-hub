import 'package:laundry_hub/ui/utils/date_format.dart';
import 'package:material_ui/material_ui.dart';

/// Стан Loading: індикатор по центру секції.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label = 'Завантаження…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(label),
        ],
      ),
    );
  }
}

/// Стан Error: зрозуміле повідомлення і кнопка повтору.
class ErrorView extends StatelessWidget {
  const ErrorView({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.cloud_off, size: 48, color: colors.error),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Спробувати ще'),
          ),
        ],
      ),
    );
  }
}

/// Плашка «показано збережені дані» для офлайн-режиму.
class CacheNotice extends StatelessWidget {
  const CacheNotice({required this.savedAt, super.key});

  final DateTime savedAt;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.secondaryContainer,
      child: ListTile(
        leading: const Icon(Icons.history),
        title: const Text('Сервер недоступний'),
        subtitle: Text(
          'Показано збережені дані від ${formatDateTime(savedAt)}',
        ),
      ),
    );
  }
}

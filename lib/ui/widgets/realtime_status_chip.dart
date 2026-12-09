import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:laundry_hub/ui/utils/date_format.dart';
import 'package:material_ui/material_ui.dart';

/// Показує стан підключення до датчиків (MQTT) і час останнього оновлення.
class RealtimeStatusChip extends StatelessWidget {
  const RealtimeStatusChip({
    required this.status,
    required this.lastUpdate,
    super.key,
  });

  final RealtimeStatus status;
  final DateTime? lastUpdate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (color, text) = switch (status) {
      RealtimeStatus.connected => (AppTheme.free, 'Датчики онлайн'),
      RealtimeStatus.connecting => (AppTheme.busy, 'Підключення…'),
      RealtimeStatus.disconnected => (colors.outline, 'Датчики офлайн'),
    };
    final updated = lastUpdate;

    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(Icons.sensors, size: 18, color: color),
        Text(text, style: TextStyle(color: color)),
        if (updated != null)
          Text(
            '· оновлено ${formatTime(updated)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}

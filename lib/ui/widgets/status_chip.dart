import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Кольорова мітка зі статусом машини.
class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key});

  final MachineStatus status;

  static Color colorOf(MachineStatus status, ColorScheme colors) {
    return switch (status) {
      MachineStatus.free => AppTheme.free,
      MachineStatus.busy => AppTheme.busy,
      MachineStatus.outOfOrder => colors.error,
    };
  }

  static String labelOf(MachineStatus status) {
    return switch (status) {
      MachineStatus.free => 'Вільна',
      MachineStatus.busy => 'Зайнята',
      MachineStatus.outOfOrder => 'Не працює',
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = colorOf(status, Theme.of(context).colorScheme);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          labelOf(status),
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

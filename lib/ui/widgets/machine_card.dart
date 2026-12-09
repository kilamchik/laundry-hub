import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/ui/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

/// Картка пральної машини: назва, поверх, статус і залишок часу.
class MachineCard extends StatelessWidget {
  const MachineCard({required this.machine, super.key, this.onTap});

  final Machine machine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = StatusChip.colorOf(machine.status, theme.colorScheme);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.local_laundry_service, color: color, size: 32),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      machine.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              StatusChip(status: machine.status),
              const SizedBox(height: 8),
              Text('Поверх ${machine.floor}', style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              _MachineDetails(machine: machine, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _MachineDetails extends StatelessWidget {
  const _MachineDetails({required this.machine, required this.color});

  final Machine machine;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;

    return switch (machine.status) {
      MachineStatus.free => Text('Можна бронювати', style: style),
      MachineStatus.outOfOrder => Text('На ремонті', style: style),
      MachineStatus.busy => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: (1 - machine.minutesLeft / 60).clamp(0.0, 1.0),
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 4),
          Text('Залишилось ${machine.minutesLeft} хв', style: style),
        ],
      ),
    };
  }
}

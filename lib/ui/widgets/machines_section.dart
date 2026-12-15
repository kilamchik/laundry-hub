import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/machines_result.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:laundry_hub/ui/widgets/machine_card.dart';
import 'package:laundry_hub/ui/widgets/realtime_status_chip.dart';
import 'package:laundry_hub/ui/widgets/responsive_grid.dart';
import 'package:laundry_hub/ui/widgets/section_title.dart';
import 'package:laundry_hub/ui/widgets/stat_card.dart';
import 'package:laundry_hub/ui/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// Статистика і сітка машин. Стани запиту обробляє [FutureBuilder]:
/// Loading → індикатор, Error → повідомлення з повтором, Success → дані.
class MachinesSection extends StatelessWidget {
  const MachinesSection({
    required this.future,
    required this.withLive,
    required this.realtime,
    required this.lastUpdate,
    required this.bookingsCount,
    required this.onMachineTap,
    required this.onRetry,
    super.key,
  });

  final Future<MachinesResult> future;

  /// Накладає оновлення з MQTT на дані з сервера.
  final List<Machine> Function(List<Machine>) withLive;
  final RealtimeStatus realtime;
  final DateTime? lastUpdate;
  final int bookingsCount;
  final ValueChanged<Machine> onMachineTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<MachinesResult>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView(label: 'Завантажуємо машини…');
        }
        final error = snapshot.error;
        if (error != null || !snapshot.hasData) {
          return ErrorView(
            message: error is DataException
                ? error.message
                : 'Не вдалося завантажити дані',
            onRetry: onRetry,
          );
        }
        return _buildData(context, snapshot.requireData);
      },
    );
  }

  Widget _buildData(BuildContext context, MachinesResult result) {
    final machines = withLive(result.machines);
    final freeCount = machines
        .where((machine) => machine.status == MachineStatus.free)
        .length;
    final cachedAt = result.cachedAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cachedAt != null) CacheNotice(savedAt: cachedAt),
        ResponsiveGrid(
          minItemWidth: 150,
          children: [
            StatCard(
              value: '$freeCount',
              label: 'Вільні машини',
              icon: Icons.check_circle_outline,
              color: AppTheme.free,
            ),
            StatCard(
              value: '$bookingsCount',
              label: 'Мої бронювання',
              icon: Icons.event_available,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
        const SectionTitle('Пральні машини'),
        RealtimeStatusChip(status: realtime, lastUpdate: lastUpdate),
        const SizedBox(height: 12),
        ResponsiveGrid(
          children: [
            for (final machine in machines)
              MachineCard(
                machine: machine,
                onTap: machine.status == MachineStatus.outOfOrder
                    ? null
                    : () => onMachineTap(machine),
              ),
          ],
        ),
      ],
    );
  }
}

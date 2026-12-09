import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:laundry_hub/ui/widgets/bookings_section.dart';
import 'package:laundry_hub/ui/widgets/machine_card.dart';
import 'package:laundry_hub/ui/widgets/realtime_status_chip.dart';
import 'package:laundry_hub/ui/widgets/responsive_grid.dart';
import 'package:laundry_hub/ui/widgets/section_title.dart';
import 'package:laundry_hub/ui/widgets/stat_card.dart';
import 'package:material_ui/material_ui.dart';

/// Вміст головного екрана: привітання, статистика, машини, бронювання.
class MainContent extends StatelessWidget {
  const MainContent({
    required this.user,
    required this.machines,
    required this.bookings,
    required this.realtime,
    required this.lastUpdate,
    required this.onMachineTap,
    required this.onEditBooking,
    required this.onDeleteBooking,
    super.key,
  });

  final User user;
  final List<Machine> machines;
  final List<Booking> bookings;
  final RealtimeStatus realtime;
  final DateTime? lastUpdate;
  final ValueChanged<Machine> onMachineTap;
  final ValueChanged<Booking> onEditBooking;
  final ValueChanged<Booking> onDeleteBooking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final freeCount = machines
        .where((machine) => machine.status == MachineStatus.free)
        .length;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Привіт, ${user.firstName}!',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTheme.gap),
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
                      value: '${bookings.length}',
                      label: 'Мої бронювання',
                      icon: Icons.event_available,
                      color: theme.colorScheme.primary,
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
                BookingsSection(
                  bookings: bookings,
                  onEdit: onEditBooking,
                  onDelete: onDeleteBooking,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

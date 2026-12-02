import 'package:laundry_hub/mock/mock_data.dart';
import 'package:laundry_hub/models/machine.dart';
import 'package:laundry_hub/routes/app_routes.dart';
import 'package:laundry_hub/theme/app_theme.dart';
import 'package:laundry_hub/widgets/booking_tile.dart';
import 'package:laundry_hub/widgets/machine_card.dart';
import 'package:laundry_hub/widgets/responsive_grid.dart';
import 'package:laundry_hub/widgets/section_title.dart';
import 'package:laundry_hub/widgets/stat_card.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран: стан пральних машин і бронювання користувача.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const machines = MockData.machines;
    final bookings = MockData.bookings;
    final freeCount = machines
        .where((machine) => machine.status == MachineStatus.free)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LaundryHub'),
        actions: [
          IconButton(
            tooltip: 'Профіль',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () =>
                Navigator.pushNamed<void>(context, AppRoutes.profile),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.gap),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                  const SectionTitle('Пральні машини'),
                  ResponsiveGrid(
                    children: [
                      for (final machine in machines)
                        MachineCard(machine: machine),
                    ],
                  ),
                  const SectionTitle('Мої бронювання'),
                  for (final booking in bookings) BookingTile(booking: booking),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

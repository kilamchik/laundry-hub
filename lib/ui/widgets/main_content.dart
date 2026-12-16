import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/ui/controllers/home_controller.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:laundry_hub/ui/widgets/bookings_section.dart';
import 'package:laundry_hub/ui/widgets/machines_section.dart';
import 'package:material_ui/material_ui.dart';

/// Вміст головного екрана: привітання, машини (FutureBuilder),
/// бронювання. Потягни вниз — оновити дані з сервера.
class MainContent extends StatelessWidget {
  const MainContent({
    required this.controller,
    required this.onMachineTap,
    required this.onEditBooking,
    required this.onDeleteBooking,
    super.key,
  });

  final HomeController controller;
  final ValueChanged<Machine> onMachineTap;
  final ValueChanged<Booking> onEditBooking;
  final ValueChanged<Booking> onDeleteBooking;

  @override
  Widget build(BuildContext context) {
    final name = controller.user?.firstName ?? '';

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: controller.refreshMachines,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Привіт, $name!',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppTheme.gap),
                  MachinesSection(
                    future: controller.machinesFuture,
                    withLive: controller.withLive,
                    realtime: controller.realtime,
                    lastUpdate: controller.lastUpdate,
                    bookingsCount: controller.bookings.length,
                    onMachineTap: onMachineTap,
                    onRetry: controller.refreshMachines,
                  ),
                  BookingsSection(
                    bookings: controller.bookings,
                    onEdit: onEditBooking,
                    onDelete: onDeleteBooking,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/logic/bookings/bookings_cubit.dart';
import 'package:laundry_hub/logic/machines/machines_cubit.dart';
import 'package:laundry_hub/ui/theme/app_theme.dart';
import 'package:laundry_hub/ui/widgets/bookings_section.dart';
import 'package:laundry_hub/ui/widgets/machines_section.dart';
import 'package:material_ui/material_ui.dart';

/// Вміст головного екрана. Потягни вниз — оновити дані з сервера.
class MainContent extends StatelessWidget {
  const MainContent({
    required this.user,
    required this.onMachineTap,
    required this.onEditBooking,
    required this.onDeleteBooking,
    super.key,
  });

  final User user;
  final ValueChanged<Machine> onMachineTap;
  final ValueChanged<Booking> onEditBooking;
  final ValueChanged<Booking> onDeleteBooking;

  @override
  Widget build(BuildContext context) {
    final bookings = context.select((BookingsCubit c) => c.state.bookings);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => context.read<MachinesCubit>().refresh(),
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
                    'Привіт, ${user.firstName}!',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppTheme.gap),
                  MachinesSection(
                    bookingsCount: bookings.length,
                    onMachineTap: onMachineTap,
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
      ),
    );
  }
}

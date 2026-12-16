import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/logic/bookings/bookings_cubit.dart';
import 'package:laundry_hub/logic/bookings/bookings_state.dart';
import 'package:laundry_hub/logic/machines/machines_cubit.dart';
import 'package:laundry_hub/logic/network/network_cubit.dart';
import 'package:laundry_hub/ui/screens/booking_form_screen.dart';
import 'package:laundry_hub/ui/utils/date_format.dart';
import 'package:laundry_hub/ui/widgets/feedback.dart';
import 'package:laundry_hub/ui/widgets/main_app_bar.dart';
import 'package:laundry_hub/ui/widgets/main_content.dart';
import 'package:laundry_hub/ui/widgets/offline_banner.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран. Лише відображає стан Cubit-ів і передає їм дії:
/// жодних прямих викликів репозиторіїв.
class MainScreen extends StatelessWidget {
  const MainScreen({required this.user, super.key});

  final User user;

  bool _ensureOnline(BuildContext context) {
    if (context.read<NetworkCubit>().state) return true;
    showAppSnackBar(
      context,
      'Немає інтернету: дія недоступна в офлайн-режимі',
      isError: true,
    );
    return false;
  }

  /// Create (booking == null) або Update.
  Future<void> _openForm(
    BuildContext context, {
    Booking? booking,
    Machine? machine,
  }) async {
    if (!_ensureOnline(context)) return;
    final bookings = context.read<BookingsCubit>();
    final result = await BookingFormScreen.open(
      context,
      userEmail: user.email,
      machines: context.read<MachinesCubit>().state.machines,
      initial: booking,
      preselectedMachineId: machine?.id,
    );
    if (result != null) await bookings.save(result, isNew: booking == null);
  }

  /// Delete з підтвердженням.
  Future<void> _delete(BuildContext context, Booking booking) async {
    if (!_ensureOnline(context)) return;
    final bookings = context.read<BookingsCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Скасувати бронювання?',
      message: '${booking.machineName}, ${formatDateTime(booking.start)}',
      confirmLabel: 'Так, скасувати',
    );
    if (confirmed) await bookings.delete(booking);
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.select((BookingsCubit c) => c.state.isSaving);

    return BlocListener<BookingsCubit, BookingsState>(
      listenWhen: (_, state) => state.feedback != null,
      listener: (context, state) {
        final feedback = state.feedback;
        if (feedback == null) return;
        showAppSnackBar(context, feedback.message, isError: feedback.isError);
      },
      child: Scaffold(
        appBar: MainAppBar(isLoading: isSaving),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: isSaving ? null : () => _openForm(context),
          icon: const Icon(Icons.add),
          label: const Text('Забронювати'),
        ),
        body: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: MainContent(
                user: user,
                onMachineTap: (m) => _openForm(context, machine: m),
                onEditBooking: (b) => _openForm(context, booking: b),
                onDeleteBooking: (b) => _delete(context, b),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

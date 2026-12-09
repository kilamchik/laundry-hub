import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/ui/controllers/home_controller.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/screens/booking_form_screen.dart';
import 'package:laundry_hub/ui/utils/date_format.dart';
import 'package:laundry_hub/ui/widgets/feedback.dart';
import 'package:laundry_hub/ui/widgets/main_app_bar.dart';
import 'package:laundry_hub/ui/widgets/main_content.dart';
import 'package:laundry_hub/ui/widgets/offline_banner.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран: стан машин наживо (MQTT), мережа, CRUD бронювань.
class MainScreen extends StatefulWidget {
  const MainScreen({required this.createController, super.key});

  /// Фабрика контролера: екран створює його сам і сам знищує.
  final HomeController Function() createController;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final HomeController _controller = widget.createController();

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final hasSession = await _controller.init();
    if (hasSession || !mounted) return;
    Navigator.pushReplacementNamed<void, void>(context, AppRoutes.login);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Без мережі дії блокуються (режим обмеженої функціональності).
  bool _ensureOnline() {
    if (_controller.isOnline) return true;
    showAppSnackBar(
      context,
      'Немає інтернету: дія недоступна в офлайн-режимі',
      isError: true,
    );
    return false;
  }

  Future<void> _openForm({Booking? booking, Machine? machine}) async {
    final user = _controller.user;
    if (user == null || !_ensureOnline()) return;
    final result = await BookingFormScreen.open(
      context,
      userEmail: user.email,
      machines: _controller.machines,
      initial: booking,
      preselectedMachineId: machine?.id,
    );
    if (result == null || !mounted) return;

    final repo = _controller.bookingRepository;
    await _mutate(
      () => booking == null ? repo.add(result) : repo.update(result),
      booking == null ? 'Бронювання створено' : 'Бронювання оновлено',
    );
  }

  Future<void> _delete(Booking booking) async {
    if (!_ensureOnline()) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Скасувати бронювання?',
      message: '${booking.machineName}, ${formatDateTime(booking.start)}',
      confirmLabel: 'Так, скасувати',
    );
    if (!confirmed || !mounted) return;

    await _mutate(
      () => _controller.bookingRepository.delete(booking.id),
      'Бронювання скасовано',
    );
  }

  Future<void> _mutate(Future<void> Function() action, String success) async {
    final error = await _controller.mutate(action);
    if (!mounted) return;
    showAppSnackBar(context, error ?? success, isError: error != null);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final user = _controller.user;
        final busy = _controller.isLoading && user != null;

        return Scaffold(
          appBar: MainAppBar(isLoading: busy),
          floatingActionButton: user == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: busy ? null : _openForm,
                  icon: const Icon(Icons.add),
                  label: const Text('Забронювати'),
                ),
          body: user == null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    if (!_controller.isOnline) const OfflineBanner(),
                    Expanded(
                      child: MainContent(
                        user: user,
                        machines: _controller.machines,
                        bookings: _controller.bookings,
                        realtime: _controller.realtime,
                        lastUpdate: _controller.lastUpdate,
                        onMachineTap: (machine) => _openForm(machine: machine),
                        onEditBooking: (booking) => _openForm(booking: booking),
                        onDeleteBooking: _delete,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

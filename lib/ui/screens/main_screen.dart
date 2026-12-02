import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/ui/routes/app_routes.dart';
import 'package:laundry_hub/ui/screens/booking_form_screen.dart';
import 'package:laundry_hub/ui/utils/date_format.dart';
import 'package:laundry_hub/ui/widgets/feedback.dart';
import 'package:laundry_hub/ui/widgets/main_app_bar.dart';
import 'package:laundry_hub/ui/widgets/main_content.dart';
import 'package:material_ui/material_ui.dart';

/// Головний екран: стан машин і CRUD бронювань користувача.
class MainScreen extends StatefulWidget {
  const MainScreen({
    required this.authRepository,
    required this.bookingRepository,
    required this.machineRepository,
    super.key,
  });

  final IAuthRepository authRepository;
  final IBookingRepository bookingRepository;
  final IMachineRepository machineRepository;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  User? _user;
  List<Machine> _machines = const [];
  List<Booking> _bookings = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await widget.authRepository.currentUser();
    if (!mounted) return;
    if (user == null) {
      Navigator.pushReplacementNamed<void, void>(context, AppRoutes.login);
      return;
    }
    final machines = await widget.machineRepository.getAll();
    final bookings = await widget.bookingRepository.getForUser(user.email);
    if (!mounted) return;
    setState(() {
      _user = user;
      _machines = machines;
      _bookings = bookings;
      _isLoading = false;
    });
  }

  /// Create (booking == null) або Update (booking != null).
  Future<void> _openForm({Booking? booking, Machine? machine}) async {
    final user = _user;
    if (user == null) return;
    final result = await BookingFormScreen.open(
      context,
      userEmail: user.email,
      machines: _machines,
      initial: booking,
      preselectedMachineId: machine?.id,
    );
    if (result == null || !mounted) return;

    final repo = widget.bookingRepository;
    await _mutate(
      user,
      () => booking == null ? repo.add(result) : repo.update(result),
      booking == null ? 'Бронювання створено' : 'Бронювання оновлено',
    );
  }

  Future<void> _delete(Booking booking) async {
    final user = _user;
    if (user == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Скасувати бронювання?',
      message: '${booking.machineName}, ${formatDateTime(booking.start)}',
      confirmLabel: 'Так, скасувати',
    );
    if (!confirmed || !mounted) return;

    await _mutate(
      user,
      () => widget.bookingRepository.delete(booking.id),
      'Бронювання скасовано',
    );
  }

  /// Виконує операцію (C/U/D) і перечитує список (R).
  Future<void> _mutate(
    User user,
    Future<void> Function() action,
    String successMessage,
  ) async {
    setState(() {
      _isLoading = true;
    });
    try {
      await action();
      if (mounted) showAppSnackBar(context, successMessage);
    } on BookingConflictException catch (error) {
      if (mounted) showAppSnackBar(context, error.message, isError: true);
    }
    final bookings = await widget.bookingRepository.getForUser(user.email);
    if (!mounted) return;
    setState(() {
      _bookings = bookings;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;

    return Scaffold(
      appBar: MainAppBar(isLoading: _isLoading && user != null),
      floatingActionButton: user == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _isLoading ? null : _openForm,
              icon: const Icon(Icons.add),
              label: const Text('Забронювати'),
            ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : MainContent(
              user: user,
              machines: _machines,
              bookings: _bookings,
              onMachineTap: (machine) => _openForm(machine: machine),
              onEditBooking: (booking) => _openForm(booking: booking),
              onDeleteBooking: _delete,
            ),
    );
  }
}

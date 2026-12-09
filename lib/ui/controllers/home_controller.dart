import 'dart:async';

import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/machine_status_update.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:material_ui/material_ui.dart';

/// Контролер головного екрана: тримає стан і слухає потоки
/// (мережа + MQTT). Віджет лише відображає стан і викликає методи.
class HomeController extends ChangeNotifier {
  HomeController({
    required IAuthRepository auth,
    required IBookingRepository bookings,
    required IMachineRepository machines,
    required IConnectivityService connectivity,
    required IMachineStatusService machineStatus,
  }) : _authRepo = auth,
       _bookingRepo = bookings,
       _machineRepo = machines,
       _network = connectivity,
       _sensors = machineStatus;

  final IAuthRepository _authRepo;
  final IBookingRepository _bookingRepo;
  final IMachineRepository _machineRepo;
  final IConnectivityService _network;
  final IMachineStatusService _sensors;

  StreamSubscription<bool>? _networkSub;
  StreamSubscription<RealtimeStatus>? _realtimeSub;
  StreamSubscription<MachineStatusUpdate>? _updatesSub;
  Timer? _retryTimer;
  bool _disposed = false;

  User? _user;
  List<Machine> _machines = const [];
  List<Booking> _bookings = const [];
  bool _isLoading = true;
  bool _isOnline = true;
  RealtimeStatus _realtime = RealtimeStatus.disconnected;
  DateTime? _lastUpdate;

  User? get user => _user;
  List<Machine> get machines => _machines;
  List<Booking> get bookings => _bookings;
  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline;
  RealtimeStatus get realtime => _realtime;
  DateTime? get lastUpdate => _lastUpdate;
  IBookingRepository get bookingRepository => _bookingRepo;

  /// Завантажує дані й підписується на потоки.
  /// Повертає `false`, якщо сесії немає.
  Future<bool> init() async {
    final user = await _authRepo.currentUser();
    if (user == null) return false;

    _isOnline = await _network.isOnline();
    _machines = await _machineRepo.getAll();
    _bookings = await _bookingRepo.getForUser(user.email);
    _user = user;
    _isLoading = false;
    if (_disposed) return true;

    _networkSub = _network.onStatusChange.listen(_onNetworkChanged);
    _realtimeSub = _sensors.status.listen(_onRealtimeChanged);
    _updatesSub = _sensors.updates.listen(_onMachineUpdate);
    if (_isOnline) unawaited(_sensors.connect());
    _notify();
    return true;
  }

  /// Виконує C/U/D-операцію і перечитує список.
  /// Повертає текст помилки або `null`, якщо все добре.
  Future<String?> mutate(Future<void> Function() action) async {
    final user = _user;
    if (user == null) return null;

    _isLoading = true;
    _notify();
    String? error;
    try {
      await action();
    } on BookingConflictException catch (e) {
      error = e.message;
    }
    _bookings = await _bookingRepo.getForUser(user.email);
    _isLoading = false;
    _notify();
    return error;
  }

  void _onNetworkChanged(bool online) {
    _isOnline = online;
    if (online && _realtime == RealtimeStatus.disconnected) {
      unawaited(_sensors.connect());
    }
    _notify();
  }

  void _onRealtimeChanged(RealtimeStatus status) {
    _realtime = status;
    if (status == RealtimeStatus.disconnected && _isOnline) {
      // Повторна спроба підключення через 5 секунд.
      _retryTimer?.cancel();
      _retryTimer = Timer(const Duration(seconds: 5), () {
        if (!_disposed && _isOnline) unawaited(_sensors.connect());
      });
    }
    _notify();
  }

  void _onMachineUpdate(MachineStatusUpdate update) {
    _machines = [
      for (final machine in _machines)
        if (machine.id == update.machineId)
          machine.copyWith(
            status: update.status,
            minutesLeft: update.minutesLeft,
          )
        else
          machine,
    ];
    _lastUpdate = DateTime.now();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Обовʼязково закриваємо підписки, щоб не було витоків памʼяті.
  @override
  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    _networkSub?.cancel();
    _realtimeSub?.cancel();
    _updatesSub?.cancel();
    _sensors.disconnect();
    super.dispose();
  }
}

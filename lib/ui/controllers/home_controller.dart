import 'dart:async';

import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/machine_status_update.dart';
import 'package:laundry_hub/domain/models/machines_result.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:laundry_hub/ui/controllers/reconnect_timer.dart';
import 'package:material_ui/material_ui.dart';

/// Контролер головного екрана: стан + підписки на мережу і MQTT.
class HomeController extends ChangeNotifier {
  HomeController({
    required this.authRepo,
    required this.bookingRepo,
    required this.machineRepo,
    required this.network,
    required this.sensors,
  });

  final IAuthRepository authRepo;
  final IBookingRepository bookingRepo;
  final IMachineRepository machineRepo;
  final IConnectivityService network;
  final IMachineStatusService sensors;
  final List<StreamSubscription<Object>> _subs = [];
  final Map<String, MachineStatusUpdate> _live = {};
  late final ReconnectTimer _reconnect = ReconnectTimer(() async {
    if (!_disposed && _isOnline) await sensors.connect();
  });
  bool _disposed = false;
  User? _user;
  late Future<MachinesResult> _machinesFuture;
  List<Machine> _loaded = const [];
  List<Booking> _bookings = const [];
  bool _isLoading = true;
  bool _isOnline = true;
  RealtimeStatus _realtime = RealtimeStatus.disconnected;
  DateTime? _lastUpdate;
  User? get user => _user;

  /// Future для FutureBuilder: створюється тут, а не в build(),
  /// тому перебудова екрана не робить повторний запит.
  Future<MachinesResult> get machinesFuture => _machinesFuture;
  List<Machine> get machines => _loaded.withUpdates(_live);
  List<Machine> withLive(List<Machine> base) => base.withUpdates(_live);
  List<Booking> get bookings => _bookings;
  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline;
  RealtimeStatus get realtime => _realtime;
  DateTime? get lastUpdate => _lastUpdate;

  /// Повертає `false`, якщо сесії немає.
  Future<bool> init() async {
    final user = await authRepo.currentUser();
    if (user == null) return false;
    _user = user;
    _machinesFuture = _loadMachines()..ignore();
    _isOnline = await network.isOnline();
    _bookings = await bookingRepo.getForUser(user.email);
    _isLoading = false;
    if (_disposed) return true;
    _subs
      ..add(network.onStatusChange.listen(_onNetworkChanged))
      ..add(sensors.status.listen(_onRealtimeChanged))
      ..add(sensors.updates.listen(_onMachineUpdate));
    if (_isOnline) unawaited(sensors.connect());
    _notify();
    return true;
  }

  /// Pull-to-refresh / «Спробувати ще»: новий запит до сервера.
  Future<void> refreshMachines() async {
    _machinesFuture = _loadMachines()..ignore();
    _notify();
    try {
      await _machinesFuture;
    } catch (_) {
      // помилку покаже FutureBuilder
    }
  }

  Future<MachinesResult> _loadMachines() async {
    final result = await machineRepo.getAll();
    _loaded = result.machines;
    _live.clear();
    return result;
  }

  /// C/U/D-операція + перечитування. Повертає текст помилки або `null`.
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
    _bookings = await bookingRepo.getForUser(user.email);
    _isLoading = false;
    _notify();
    return error;
  }

  void _onNetworkChanged(bool online) {
    _isOnline = online;
    if (online && _realtime == RealtimeStatus.disconnected) {
      unawaited(sensors.connect());
    }
    _notify();
  }

  void _onRealtimeChanged(RealtimeStatus status) {
    _realtime = status;
    if (status == RealtimeStatus.disconnected && _isOnline) {
      _reconnect.schedule(); // повтор через 5 секунд
    }
    _notify();
  }

  void _onMachineUpdate(MachineStatusUpdate update) {
    _live[update.machineId] = update;
    _lastUpdate = DateTime.now();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// Закриваємо підписки й таймер, щоб не було витоків памʼяті.
  @override
  void dispose() {
    _disposed = true;
    _reconnect.cancel();
    for (final sub in _subs) {
      sub.cancel();
    }
    sensors.disconnect();
    super.dispose();
  }
}

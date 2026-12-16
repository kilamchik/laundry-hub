import 'dart:async';

import 'package:laundry_hub/data/cache/machine_cache.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine_status_update.dart';
import 'package:laundry_hub/domain/models/machines_result.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';
import 'package:laundry_hub/domain/services/flashlight_service.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';

/// In-memory реалізації репозиторіїв для тестів.
///
/// Наочний приклад інверсії залежностей: UI працює з ними так само,
/// як із SharedPreferences, бо знає лише про інтерфейси.
class InMemoryAuthRepository implements IAuthRepository {
  final Map<String, User> _users = {};
  String? _session;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String room,
    required String password,
  }) async {
    if (_users.containsKey(email)) {
      throw const AuthException('Користувач з таким email вже існує');
    }
    final user = User(
      name: name,
      email: email,
      room: room,
      passwordHash: password,
    );
    _users[email] = user;
    _session = email;
    return user;
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final user = _users[email];
    if (user == null || user.passwordHash != password) {
      throw const AuthException('Невірний email або пароль');
    }
    _session = email;
    return user;
  }

  @override
  Future<User?> currentUser() async => _users[_session];

  @override
  Future<void> logout() async {
    _session = null;
  }
}

class InMemoryBookingRepository implements IBookingRepository {
  InMemoryBookingRepository([List<Booking> initial = const []])
    : _items = [...initial];

  final List<Booking> _items;

  @override
  Future<List<Booking>> getForUser(String userEmail) async {
    return _items.where((booking) => booking.userEmail == userEmail).toList();
  }

  @override
  Future<void> add(Booking booking) async {
    _checkConflict(booking);
    _items.add(booking);
  }

  @override
  Future<void> update(Booking booking) async {
    _checkConflict(booking);
    final index = _items.indexWhere((item) => item.id == booking.id);
    _items[index] = booking;
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((booking) => booking.id == id);
  }

  void _checkConflict(Booking booking) {
    if (_items.any((o) => o.id != booking.id && o.overlaps(booking))) {
      throw const BookingConflictException('Час зайнятий');
    }
  }
}

class FakeConnectivityService implements IConnectivityService {
  FakeConnectivityService({this.online = true});

  bool online;
  final StreamController<bool> _changes = StreamController<bool>.broadcast();

  /// Імітує вмикання / вимикання мережі.
  void setOnline(bool value) {
    online = value;
    _changes.add(value);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onStatusChange => _changes.stream;
}

class FakeMachineStatusService implements IMachineStatusService {
  final StreamController<MachineStatusUpdate> _updates =
      StreamController<MachineStatusUpdate>.broadcast();
  final StreamController<RealtimeStatus> _status =
      StreamController<RealtimeStatus>.broadcast();

  /// Імітує повідомлення від MQTT-брокера.
  void emit(MachineStatusUpdate update) => _updates.add(update);

  @override
  Stream<MachineStatusUpdate> get updates => _updates.stream;

  @override
  Stream<RealtimeStatus> get status => _status.stream;

  @override
  Future<void> connect() async => _status.add(RealtimeStatus.connected);

  @override
  void disconnect() => _status.add(RealtimeStatus.disconnected);
}

/// Репозиторій машин, що віддає задані дані або кидає помилку.
class FakeMachineRepository implements IMachineRepository {
  FakeMachineRepository({this.result, this.error});

  MachinesResult? result;
  DataException? error;
  int calls = 0;

  @override
  Future<MachinesResult> getAll() async {
    calls++;
    final failure = error;
    if (failure != null) throw failure;
    return result ?? const MachinesResult([]);
  }
}

/// Кеш у памʼяті для тестів Offline-First логіки.
class InMemoryMachineCache implements IMachineCache {
  MachinesResult? saved;

  @override
  Future<void> save(MachinesResult result) async {
    saved = MachinesResult(result.machines, cachedAt: DateTime(2026, 12, 9));
  }

  @override
  Future<MachinesResult?> load() async => saved;
}

/// Ліхтарик для тестів: [available] = false імітує iOS / емулятор.
class FakeFlashlightService implements IFlashlightService {
  FakeFlashlightService({this.available = true});

  final bool available;
  bool isOn = false;

  @override
  Future<bool> toggle() async {
    if (!available) {
      throw const FlashlightUnavailableException(
        'Ліхтарик підтримується лише на Android',
      );
    }
    return isOn = !isOn;
  }
}

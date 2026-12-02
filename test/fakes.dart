import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';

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

import 'dart:convert';

import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Реалізація [IBookingRepository] на базі SharedPreferences.
///
/// Усі бронювання зберігаються одним JSON-списком.
class PrefsBookingRepository implements IBookingRepository {
  PrefsBookingRepository(this._prefs);

  static const String _key = 'bookings';
  static const Duration _latency = Duration(milliseconds: 400);

  final SharedPreferencesAsync _prefs;

  @override
  Future<List<Booking>> getForUser(String userEmail) async {
    await Future<void>.delayed(_latency);
    final all = await _readAll();
    return all.where((booking) => booking.userEmail == userEmail).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  @override
  Future<void> add(Booking booking) async {
    await Future<void>.delayed(_latency);
    final all = await _readAll();
    _ensureNoConflict(all, booking);
    await _writeAll([...all, booking]);
  }

  @override
  Future<void> update(Booking booking) async {
    await Future<void>.delayed(_latency);
    final all = await _readAll();
    _ensureNoConflict(all, booking);
    await _writeAll([
      for (final item in all)
        if (item.id == booking.id) booking else item,
    ]);
  }

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(_latency);
    final all = await _readAll();
    await _writeAll(all.where((booking) => booking.id != id).toList());
  }

  void _ensureNoConflict(List<Booking> all, Booking booking) {
    final hasConflict = all.any(
      (other) => other.id != booking.id && other.overlaps(booking),
    );
    if (hasConflict) {
      throw BookingConflictException(
        '${booking.machineName} вже заброньована на цей час',
      );
    }
  }

  Future<List<Booking>> _readAll() async {
    final raw = await _prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => Booking.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _writeAll(List<Booking> bookings) {
    final json = bookings.map((booking) => booking.toJson()).toList();
    return _prefs.setString(_key, jsonEncode(json));
  }
}

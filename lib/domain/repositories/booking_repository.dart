import 'package:laundry_hub/domain/models/booking.dart';

/// Помилка: машина вже заброньована на цей час.
class BookingConflictException implements Exception {
  const BookingConflictException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Контракт CRUD-операцій над бронюваннями.
abstract interface class IBookingRepository {
  /// Бронювання користувача, відсортовані за часом початку.
  Future<List<Booking>> getForUser(String userEmail);

  /// Кидає [BookingConflictException], якщо час зайнятий.
  Future<void> add(Booking booking);

  /// Кидає [BookingConflictException], якщо час зайнятий.
  Future<void> update(Booking booking);

  Future<void> delete(String id);
}

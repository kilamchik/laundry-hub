import 'package:flutter/foundation.dart';
import 'package:laundry_hub/domain/models/booking.dart';

/// Незмінний стан форми бронювання.
@immutable
class BookingFormState {
  const BookingFormState({
    this.machineId,
    this.start,
    this.durationMinutes = 60,
    this.machineError,
    this.startError,
    this.result,
  });

  final String? machineId;
  final DateTime? start;
  final int durationMinutes;
  final String? machineError;
  final String? startError;

  /// Готове бронювання після успішної валідації — UI закриває форму.
  final Booking? result;

  BookingFormState copyWith({
    String? machineId,
    DateTime? start,
    int? durationMinutes,
    String? Function()? machineError,
    String? Function()? startError,
    Booking? result,
  }) {
    return BookingFormState(
      machineId: machineId ?? this.machineId,
      start: start ?? this.start,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      machineError: machineError != null ? machineError() : this.machineError,
      startError: startError != null ? startError() : this.startError,
      result: result ?? this.result,
    );
  }
}

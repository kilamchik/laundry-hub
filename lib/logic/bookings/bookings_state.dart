import 'package:flutter/foundation.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/logic/load_status.dart';

/// Одноразове повідомлення для SnackBar.
///
/// Новий обʼєкт на кожну подію, тож навіть однаковий текст
/// вдруге теж буде показано.
@immutable
class BookingFeedback {
  const BookingFeedback(this.message, {this.isError = false});

  final String message;
  final bool isError;
}

/// Незмінний стан бронювань користувача.
@immutable
class BookingsState {
  const BookingsState({
    this.status = LoadStatus.loading,
    this.bookings = const [],
    this.isSaving = false,
    this.feedback,
  });

  final LoadStatus status;
  final List<Booking> bookings;

  /// Іде створення / редагування / видалення.
  final bool isSaving;
  final BookingFeedback? feedback;

  BookingsState copyWith({
    LoadStatus? status,
    List<Booking>? bookings,
    bool? isSaving,
    BookingFeedback? feedback,
  }) {
    return BookingsState(
      status: status ?? this.status,
      bookings: bookings ?? this.bookings,
      isSaving: isSaving ?? this.isSaving,
      // feedback не переноситься: це одноразова подія.
      feedback: feedback,
    );
  }
}

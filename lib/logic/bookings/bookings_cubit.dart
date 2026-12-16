import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/repositories/booking_repository.dart';
import 'package:laundry_hub/logic/bookings/bookings_state.dart';
import 'package:laundry_hub/logic/load_status.dart';

/// CRUD бронювань. Після кожної зміни список перечитується (Read),
/// а UI просто реагує на новий [BookingsState].
class BookingsCubit extends Cubit<BookingsState> {
  BookingsCubit(this._repository, this._userEmail)
    : super(const BookingsState());

  final IBookingRepository _repository;
  final String _userEmail;

  /// Read.
  Future<void> load() async {
    final bookings = await _repository.getForUser(_userEmail);
    _emit(state.copyWith(status: LoadStatus.loaded, bookings: bookings));
  }

  /// Create (якщо [isNew]) або Update.
  Future<void> save(Booking booking, {required bool isNew}) {
    return _mutate(
      () => isNew ? _repository.add(booking) : _repository.update(booking),
      isNew ? 'Бронювання створено' : 'Бронювання оновлено',
    );
  }

  /// Delete.
  Future<void> delete(Booking booking) {
    return _mutate(
      () => _repository.delete(booking.id),
      'Бронювання скасовано',
    );
  }

  Future<void> _mutate(Future<void> Function() action, String success) async {
    _emit(state.copyWith(isSaving: true));
        var feedback = BookingFeedback(success);
    try {
      await action();
    } on BookingConflictException catch (error) {
      feedback = BookingFeedback(error.message, isError: true);
    }
    final bookings = await _repository.getForUser(_userEmail);
    _emit(
      state.copyWith(bookings: bookings, isSaving: false, feedback: feedback),
    );
  }

  void _emit(BookingsState newState) {
    if (!isClosed) emit(newState);
  }
}

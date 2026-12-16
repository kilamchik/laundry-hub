import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/validators.dart';
import 'package:laundry_hub/logic/booking_form/booking_form_state.dart';

/// Логіка форми бронювання: вибір полів і валідація.
/// Зберігає бронювання вже [BookingsCubit] на головному екрані.
class BookingFormCubit extends Cubit<BookingFormState> {
  BookingFormCubit({
    required String userEmail,
    required List<Machine> machines,
    Booking? initial,
    String? preselectedMachineId,
  }) : _email = userEmail,
       _available = machines,
       _initialId = initial?.id,
       super(
         BookingFormState(
           machineId: initial?.machineId ?? preselectedMachineId,
           start: initial?.start,
           durationMinutes: initial?.durationMinutes ?? 60,
         ),
       );

  final String _email;
  final List<Machine> _available;
  final String? _initialId;

  bool get isEdit => _initialId != null;

  void selectMachine(String? id) {
    if (id == null) return;
    emit(state.copyWith(machineId: id, machineError: () => null));
  }

  void selectStart(DateTime start) {
    emit(state.copyWith(start: start, startError: () => null));
  }

  void selectDuration(int? minutes) {
    if (minutes != null) emit(state.copyWith(durationMinutes: minutes));
  }

  /// Валідує форму; при успіху кладе готовий [Booking] у state.result.
  void submit() {
    final machineError = state.machineId == null ? 'Оберіть машину' : null;
    final startError = Validators.bookingStart(state.start);
    final start = state.start;
    final machine = _available
        .where((m) => m.id == state.machineId)
        .firstOrNull;

    if (machineError != null || startError != null) {
      emit(
        state.copyWith(
          machineError: () => machineError,
          startError: () => startError,
        ),
      );
      return;
    }
    if (machine == null || start == null) return;

    emit(
      state.copyWith(
        result: Booking(
          id: _initialId ?? DateTime.now().microsecondsSinceEpoch.toString(),
          userEmail: _email,
          machineId: machine.id,
          machineName: machine.name,
          start: start,
          durationMinutes: state.durationMinutes,
        ),
      ),
    );
  }
}

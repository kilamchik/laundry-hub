import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/logic/auth/auth_cubit.dart';
import 'package:laundry_hub/logic/auth/auth_state.dart';
import 'package:laundry_hub/logic/booking_form/booking_form_cubit.dart';
import 'package:laundry_hub/logic/bookings/bookings_cubit.dart';

import 'fakes.dart';

const String email = 'oleh@student.ua';

Future<InMemoryAuthRepository> registeredUser() async {
  final auth = InMemoryAuthRepository();
  await auth.register(
    name: 'Олег',
    email: email,
    room: '312',
    password: 'password123',
  );
  await auth.logout();
  return auth;
}

void main() {
  group('AuthCubit', () {
    test('wrong password -> error, correct -> Authenticated', () async {
      final cubit = AuthCubit(
        await registeredUser(),
        FakeConnectivityService(),
      );

      await cubit.login(email: email, password: 'wrongpass1');
      expect(
        cubit.state,
        isA<Unauthenticated>().having((s) => s.error, 'error', isNotNull),
      );

      await cubit.login(email: email, password: 'password123');
      expect(cubit.state, isA<Authenticated>());
      await cubit.close();
    });

    test('login is blocked offline', () async {
      final cubit = AuthCubit(
        await registeredUser(),
        FakeConnectivityService(online: false),
      );
      await cubit.login(email: email, password: 'password123');
      expect(
        cubit.state,
        isA<Unauthenticated>().having(
          (s) => s.error,
          'error',
          AuthCubit.offlineMessage,
        ),
      );
      await cubit.close();
    });
  });

  group('BookingsCubit', () {
    test('create and delete update the state', () async {
      final cubit = BookingsCubit(InMemoryBookingRepository(), email);
      await cubit.load();
      expect(cubit.state.bookings, isEmpty);

      final booking = Booking(
        id: 'b1',
        userEmail: email,
        machineId: 'm1',
        machineName: 'Пралка №1',
        start: DateTime(2030),
        durationMinutes: 60,
      );
      await cubit.save(booking, isNew: true);
      expect(cubit.state.bookings, hasLength(1));
      expect(cubit.state.feedback?.message, 'Бронювання створено');

      await cubit.delete(booking);
      expect(cubit.state.bookings, isEmpty);
      await cubit.close();
    });
  });

  group('BookingFormCubit', () {
    const machine = Machine(
      id: 'm1',
      name: 'Пралка №1',
      floor: 1,
      status: MachineStatus.free,
    );

    test('empty form shows validation errors', () async {
      final cubit = BookingFormCubit(userEmail: email, machines: [machine])
        ..submit();
      expect(cubit.state.machineError, isNotNull);
      expect(cubit.state.startError, isNotNull);
      expect(cubit.state.result, isNull);
      await cubit.close();
    });

    test('valid form produces a booking', () async {
      final cubit = BookingFormCubit(userEmail: email, machines: [machine])
        ..selectMachine('m1')
        ..selectStart(DateTime.now().add(const Duration(days: 1)))
        ..submit();
      expect(cubit.state.result?.machineName, 'Пралка №1');
      await cubit.close();
    });
  });
}

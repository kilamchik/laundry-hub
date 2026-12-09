import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_hub/domain/models/booking.dart';
import 'package:laundry_hub/domain/validators.dart';

void main() {
  test('email must contain @ and domain', () {
    expect(Validators.email('oleh@student.ua'), isNull);
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('oleh'), isNotNull);
    expect(Validators.email('oleh@student'), isNotNull);
  });

  test('password must have at least 8 characters', () {
    expect(Validators.password('password123'), isNull);
    expect(Validators.password('short'), isNotNull);
  });

  test('name must not contain digits', () {
    expect(Validators.name('Олег Коваленко'), isNull);
    expect(Validators.name('Олег2'), isNotNull);
    expect(Validators.name(' '), isNotNull);
  });

  test('password confirmation must match', () {
    expect(Validators.passwordConfirm('password123', 'password123'), isNull);
    expect(Validators.passwordConfirm('password124', 'password123'), isNotNull);
  });

  test('booking must start in the future', () {
    final now = DateTime(2026, 12, 2, 12);
    final later = DateTime(2026, 12, 2, 13);
    final earlier = DateTime(2026, 12, 2, 11);
    expect(Validators.bookingStart(later, now: now), isNull);
    expect(Validators.bookingStart(earlier, now: now), isNotNull);
    expect(Validators.bookingStart(null), isNotNull);
  });

  test('bookings on the same machine overlap', () {
    Booking booking(String machineId, int hour) => Booking(
      id: '$machineId$hour',
      userEmail: 'a@b.ua',
      machineId: machineId,
      machineName: 'Пралка',
      start: DateTime(2026, 12, 3, hour),
      durationMinutes: 60,
    );

    expect(booking('m1', 10).overlaps(booking('m1', 10)), isTrue);
    expect(booking('m1', 10).overlaps(booking('m1', 11)), isFalse);
    expect(booking('m1', 10).overlaps(booking('m2', 10)), isFalse);
  });
}

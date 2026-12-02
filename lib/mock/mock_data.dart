import 'package:laundry_hub/models/booking.dart';
import 'package:laundry_hub/models/machine.dart';
import 'package:laundry_hub/models/user_profile.dart';

/// Статичні дані-заглушки (Лаб. №2 — без бізнес-логіки).
abstract final class MockData {
  static const UserProfile user = UserProfile(
    name: 'Малиновський Влад',
    email: 'k1lam@gmail.com',
    dormitory: 'Гуртожиток №12',
    room: '312',
  );

  static const List<Machine> machines = [
    Machine(id: 'm1', name: 'Пралка №1', floor: 1, status: MachineStatus.free),
    Machine(
      id: 'm2',
      name: 'Пралка №2',
      floor: 1,
      status: MachineStatus.busy,
      minutesLeft: 25,
    ),
    Machine(id: 'm3', name: 'Пралка №3', floor: 2, status: MachineStatus.free),
    Machine(
      id: 'm4',
      name: 'Пралка №4',
      floor: 2,
      status: MachineStatus.busy,
      minutesLeft: 48,
    ),
    Machine(
      id: 'm5',
      name: 'Пралка №5',
      floor: 3,
      status: MachineStatus.outOfOrder,
    ),
    Machine(id: 'm6', name: 'Пралка №6', floor: 3, status: MachineStatus.free),
  ];

  static final List<Booking> bookings = [
    Booking(
      id: 'b1',
      machineName: 'Пралка №1',
      start: DateTime(2026, 12, 3, 18, 30),
      durationMinutes: 60,
    ),
    Booking(
      id: 'b2',
      machineName: 'Пралка №3',
      start: DateTime(2026, 12, 5, 9),
      durationMinutes: 45,
    ),
  ];
}

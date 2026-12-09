/// Стан пральної машини.
enum MachineStatus { free, busy, outOfOrder }

/// Пральна машина в пральні гуртожитку.
class Machine {
  const Machine({
    required this.id,
    required this.name,
    required this.floor,
    required this.status,
    this.minutesLeft = 0,
  });

  final String id;
  final String name;
  final int floor;
  final MachineStatus status;

  /// Скільки хвилин лишилось до кінця прання (для зайнятої машини).
  final int minutesLeft;

  /// Нова машина з оновленим станом (обʼєкт незмінний).
  Machine copyWith({MachineStatus? status, int? minutesLeft}) {
    return Machine(
      id: id,
      name: name,
      floor: floor,
      status: status ?? this.status,
      minutesLeft: minutesLeft ?? this.minutesLeft,
    );
  }
}

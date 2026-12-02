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
}

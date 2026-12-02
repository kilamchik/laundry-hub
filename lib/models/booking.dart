/// Бронювання пральної машини користувачем.
class Booking {
  const Booking({
    required this.id,
    required this.machineName,
    required this.start,
    required this.durationMinutes,
  });

  final String id;
  final String machineName;
  final DateTime start;
  final int durationMinutes;
}

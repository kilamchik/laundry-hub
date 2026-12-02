/// Бронювання пральної машини користувачем.
class Booking {
  const Booking({
    required this.id,
    required this.userEmail,
    required this.machineId,
    required this.machineName,
    required this.start,
    required this.durationMinutes,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      userEmail: json['userEmail'] as String,
      machineId: json['machineId'] as String,
      machineName: json['machineName'] as String,
      start: DateTime.parse(json['start'] as String),
      durationMinutes: json['durationMinutes'] as int,
    );
  }

  final String id;
  final String userEmail;
  final String machineId;
  final String machineName;
  final DateTime start;
  final int durationMinutes;

  DateTime get end => start.add(Duration(minutes: durationMinutes));

  /// Чи перетинається це бронювання з [other] на тій самій машині.
  bool overlaps(Booking other) {
    return machineId == other.machineId &&
        start.isBefore(other.end) &&
        other.start.isBefore(end);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userEmail': userEmail,
    'machineId': machineId,
    'machineName': machineName,
    'start': start.toIso8601String(),
    'durationMinutes': durationMinutes,
  };
}

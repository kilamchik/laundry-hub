/// Дані профілю студента.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.dormitory,
    required this.room,
  });

  final String name;
  final String email;
  final String dormitory;
  final String room;
}

/// Зареєстрований користувач (студент).
class User {
  const User({
    required this.name,
    required this.email,
    required this.room,
    required this.passwordHash,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      name: json['name'] as String,
      email: json['email'] as String,
      room: json['room'] as String,
      passwordHash: json['passwordHash'] as String,
    );
  }

  final String name;
  final String email;

  /// Гуртожиток і кімната, наприклад «Гуртожиток №4, к. 312».
  final String room;

  /// Пароль зберігається лише у вигляді SHA-256 хешу.
  final String passwordHash;

  String get firstName => name.trim().split(' ').first;

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'room': room,
    'passwordHash': passwordHash,
  };
}

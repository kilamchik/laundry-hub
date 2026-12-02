import 'package:laundry_hub/domain/models/user.dart';

/// Помилка авторизації з повідомленням для користувача.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Контракт роботи з користувачами та сесією.
///
/// UI залежить лише від цієї абстракції, тому локальне сховище
/// можна замінити на REST API без змін в екранах.
abstract interface class IAuthRepository {
  /// Створює користувача і одразу відкриває для нього сесію.
  /// Кидає [AuthException], якщо email уже зайнятий.
  Future<User> register({
    required String name,
    required String email,
    required String room,
    required String password,
  });

  /// Кидає [AuthException], якщо email або пароль невірні.
  Future<User> login({required String email, required String password});

  /// Поточний користувач або `null`, якщо сесії немає.
  Future<User?> currentUser();

  Future<void> logout();
}

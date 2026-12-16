import 'package:flutter/foundation.dart';
import 'package:laundry_hub/domain/models/user.dart';

/// Стани авторизації. Усі незмінні: лише `final`-поля і `const`.
@immutable
sealed class AuthState {
  const AuthState();

  /// Поточний користувач, якщо він увійшов.
  User? get user => null;
}

/// Ще не перевіряли збережену сесію (Splash).
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Йде вхід, реєстрація або вихід.
final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class Authenticated extends AuthState {
  const Authenticated(this.user);

  @override
  final User user;
}

/// Користувач не увійшов. [error] — причина невдалої спроби.
final class Unauthenticated extends AuthState {
  const Unauthenticated({this.error});

  final String? error;
}

import 'dart:convert';

import 'package:laundry_hub/data/security/password_hasher.dart';
import 'package:laundry_hub/domain/models/user.dart';
import 'package:laundry_hub/domain/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Реалізація [IAuthRepository] на базі SharedPreferences.
///
/// Користувачі зберігаються як JSON-обʼєкт `email -> user`,
/// email поточної сесії — окремим ключем.
class PrefsAuthRepository implements IAuthRepository {
  PrefsAuthRepository(this._prefs);

  static const String _usersKey = 'users';
  static const String _sessionKey = 'session_email';

  /// Невелика затримка, щоб було видно індикатор завантаження.
  static const Duration _latency = Duration(milliseconds: 400);

  final SharedPreferencesAsync _prefs;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String room,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    final users = await _readUsers();
    final key = _normalize(email);
    if (users.containsKey(key)) {
      throw const AuthException('Користувач з таким email вже існує');
    }

    final user = User(
      name: name.trim(),
      email: key,
      room: room.trim(),
      passwordHash: hashPassword(password),
    );
    await _writeUsers({...users, key: user});
    await _prefs.setString(_sessionKey, key);
    return user;
  }

  @override
  Future<User> login({required String email, required String password}) async {
    await Future<void>.delayed(_latency);
    final users = await _readUsers();
    final user = users[_normalize(email)];
    if (user == null || user.passwordHash != hashPassword(password)) {
      throw const AuthException('Невірний email або пароль');
    }
    await _prefs.setString(_sessionKey, user.email);
    return user;
  }

  @override
  Future<User?> currentUser() async {
    final email = await _prefs.getString(_sessionKey);
    if (email == null) return null;
    final users = await _readUsers();
    return users[email];
  }

  @override
  Future<void> logout() => _prefs.remove(_sessionKey);

  String _normalize(String email) => email.trim().toLowerCase();

  Future<Map<String, User>> _readUsers() async {
    final raw = await _prefs.getString(_usersKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (email, json) =>
          MapEntry(email, User.fromJson(json as Map<String, dynamic>)),
    );
  }

  Future<void> _writeUsers(Map<String, User> users) {
    final json = users.map((email, user) => MapEntry(email, user.toJson()));
    return _prefs.setString(_usersKey, jsonEncode(json));
  }
}

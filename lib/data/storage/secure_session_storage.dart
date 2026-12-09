import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:laundry_hub/domain/repositories/session_storage.dart';

/// Сесія в захищеному сховищі ОС
/// (Android Keystore / iOS Keychain), а не у відкритих SharedPreferences.
class SecureSessionStorage implements ISessionStorage {
  SecureSessionStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'session_email';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String email) => _storage.write(key: _key, value: email);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

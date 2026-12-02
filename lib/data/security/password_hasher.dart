import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Хешує пароль, щоб не зберігати його у відкритому вигляді.
String hashPassword(String password) {
  return sha256.convert(utf8.encode(password)).toString();
}

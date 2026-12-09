/// Контракт зберігання сесії користувача.
abstract interface class ISessionStorage {
  /// Email користувача з активною сесією або `null`.
  Future<String?> read();

  Future<void> write(String email);

  Future<void> clear();
}

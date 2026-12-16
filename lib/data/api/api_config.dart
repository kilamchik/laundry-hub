/// Налаштування REST API (MockAPI.io).
abstract final class ApiConfig {
  /// Базова адреса проєкту на mockapi.io.
  /// Заміни на свою: Project → API endpoint.
  static const String baseUrl =
      'https://6b21520c8adfc6ddf4fca950.mockapi.io/api/v1';

  static const String machinesPath = '/machines';

  static const Duration timeout = Duration(seconds: 8);
}

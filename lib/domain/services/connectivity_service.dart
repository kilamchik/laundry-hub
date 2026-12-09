/// Контракт моніторингу стану мережі.
abstract interface class IConnectivityService {
  /// Разова перевірка: чи є зараз мережа.
  Future<bool> isOnline();

  /// Потік змін стану мережі: `true` — онлайн, `false` — офлайн.
  Stream<bool> get onStatusChange;
}

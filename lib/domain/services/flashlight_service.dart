/// Ліхтарик недоступний (не та платформа, немає спалаху тощо).
class FlashlightUnavailableException implements Exception {
  const FlashlightUnavailableException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Контракт керування ліхтариком пристрою.
abstract interface class IFlashlightService {
  /// Перемикає ліхтарик і повертає новий стан (`true` — увімкнено).
  /// Кидає [FlashlightUnavailableException], якщо ліхтарик недоступний.
  Future<bool> toggle();
}

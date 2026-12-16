import 'package:laundry_hub/domain/models/machines_result.dart';

/// Помилка отримання даних з повідомленням для користувача.
class DataException implements Exception {
  const DataException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Контракт отримання списку пральних машин.
///
/// Реалізації: статичний мок (Лаб. 3), REST API, REST API + кеш.
/// UI про них не знає — працює лише з цим інтерфейсом.
abstract interface class IMachineRepository {
  /// Кидає [DataException], якщо даних отримати не вдалося.
  Future<MachinesResult> getAll();
}

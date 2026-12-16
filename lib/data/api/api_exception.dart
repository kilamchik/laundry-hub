import 'package:laundry_hub/domain/repositories/machine_repository.dart';

/// Помилка мережевого запиту з людським повідомленням.
class ApiException extends DataException {
  const ApiException(super.message, {this.statusCode});

  /// Перекладає HTTP-статус (не 2xx) у зрозуміле користувачу повідомлення.
  factory ApiException.fromStatus(int statusCode) {
    final message = switch (statusCode) {
      400 => 'Некоректний запит до сервера',
      401 || 403 => 'Немає доступу. Увійдіть знову',
      404 => 'Дані не знайдено на сервері',
      429 => 'Забагато запитів. Спробуйте пізніше',
      >= 500 => 'Сервер тимчасово недоступний',
      _ => 'Помилка сервера (код $statusCode)',
    };
    return ApiException(message, statusCode: statusCode);
  }

  final int? statusCode;
}

import 'package:laundry_hub/domain/models/machine_status_update.dart';

/// Стан підключення до джерела даних у реальному часі.
enum RealtimeStatus { disconnected, connecting, connected }

/// Контракт отримання стану машин у реальному часі (від IoT-датчиків).
///
/// UI не знає, що всередині MQTT — реалізацію можна замінити.
abstract interface class IMachineStatusService {
  /// Потік оновлень стану машин.
  Stream<MachineStatusUpdate> get updates;

  /// Потік змін стану підключення.
  Stream<RealtimeStatus> get status;

  Future<void> connect();

  void disconnect();
}

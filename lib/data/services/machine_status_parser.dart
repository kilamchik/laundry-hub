import 'dart:convert';

import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/machine_status_update.dart';

/// Налаштування MQTT: брокер і топіки.
abstract final class MqttConfig {
  static const String host = 'broker.hivemq.com';
  static const int port = 1883;

  /// Унікальний префікс, щоб не перетинатися з іншими на публічному брокері.
  static const String baseTopic = 'laundryhub/kilamchik';

  /// Підписка на всі машини: `+` — wildcard для id машини.
  static const String statusTopic = '$baseTopic/machines/+/status';
}

/// Розбирає повідомлення від датчика.
///
/// Топік: `laundryhub/kilamchik/machines/{machineId}/status`.
/// Payload (JSON): `{"status": "busy", "minutesLeft": 25}`,
/// де status — `free`, `busy` або `out_of_order`.
/// Повертає `null`, якщо топік або payload некоректні.
MachineStatusUpdate? parseMachineStatus(String topic, String payload) {
  const prefix = '${MqttConfig.baseTopic}/machines/';
  if (!topic.startsWith(prefix) || !topic.endsWith('/status')) return null;

  final machineId = topic.substring(prefix.length, topic.length - 7);
  if (machineId.isEmpty || machineId.contains('/')) return null;

  final Object? json;
  try {
    json = jsonDecode(payload);
  } on FormatException {
    return null;
  }
  if (json is! Map<String, dynamic>) return null;

  final status = switch (json['status']) {
    'free' => MachineStatus.free,
    'busy' => MachineStatus.busy,
    'out_of_order' => MachineStatus.outOfOrder,
    _ => null,
  };
  if (status == null) return null;

  final minutes = json['minutesLeft'];
  return MachineStatusUpdate(
    machineId: machineId,
    status: status,
    minutesLeft: minutes is int ? minutes.clamp(0, 600) : 0,
  );
}

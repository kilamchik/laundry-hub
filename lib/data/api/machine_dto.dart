import 'package:laundry_hub/domain/models/machine.dart';

/// DTO (Data Transfer Object): машина у форматі JSON сервера.
///
/// Відокремлює формат API від доменної моделі [Machine]:
/// якщо сервер змінить поля, правиться лише цей файл.
class MachineDto {
  const MachineDto({
    required this.code,
    required this.name,
    required this.floor,
    required this.status,
    required this.minutesLeft,
  });

  /// Кидає [FormatException], якщо JSON не відповідає очікуваному.
  factory MachineDto.fromJson(Map<String, dynamic> json) {
    final code = json['code'] ?? json['id'];
    final name = json['name'];
    final floor = json['floor'];
    if (code is! String || name is! String || floor is! num) {
      throw FormatException('Некоректна машина: $json');
    }
    final status = json['status'];
    final minutes = json['minutesLeft'];
    return MachineDto(
      code: code,
      name: name,
      floor: floor.toInt(),
      status: status is String ? status : 'free',
      minutesLeft: minutes is num ? minutes.toInt() : 0,
    );
  }

  factory MachineDto.fromDomain(Machine machine) {
    return MachineDto(
      code: machine.id,
      name: machine.name,
      floor: machine.floor,
      status: switch (machine.status) {
        MachineStatus.free => 'free',
        MachineStatus.busy => 'busy',
        MachineStatus.outOfOrder => 'out_of_order',
      },
      minutesLeft: machine.minutesLeft,
    );
  }

  /// Апаратний код датчика (m1…m6) — той самий, що в MQTT-топіку.
  final String code;
  final String name;
  final int floor;
  final String status;
  final int minutesLeft;

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'floor': floor,
    'status': status,
    'minutesLeft': minutesLeft,
  };

  /// Мапер DTO → доменна модель.
  Machine toDomain() {
    return Machine(
      id: code,
      name: name,
      floor: floor,
      status: switch (status) {
        'busy' => MachineStatus.busy,
        'out_of_order' => MachineStatus.outOfOrder,
        _ => MachineStatus.free,
      },
      minutesLeft: minutesLeft,
    );
  }
}

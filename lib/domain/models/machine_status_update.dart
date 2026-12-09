import 'package:laundry_hub/domain/models/machine.dart';

/// Оновлення стану машини, що прийшло від IoT-датчика.
class MachineStatusUpdate {
  const MachineStatusUpdate({
    required this.machineId,
    required this.status,
    this.minutesLeft = 0,
  });

  final String machineId;
  final MachineStatus status;
  final int minutesLeft;
}

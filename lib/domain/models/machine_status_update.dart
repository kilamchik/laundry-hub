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

/// Накладає «живі» оновлення від датчиків на список машин.
extension MachineListUpdates on List<Machine> {
  List<Machine> withUpdates(Map<String, MachineStatusUpdate> updates) {
    return [
      for (final machine in this)
        if (updates[machine.id] case final update?)
          machine.copyWith(
            status: update.status,
            minutesLeft: update.minutesLeft,
          )
        else
          machine,
    ];
  }
}

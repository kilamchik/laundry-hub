import 'package:flutter/foundation.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:laundry_hub/logic/load_status.dart';

/// Незмінний стан списку машин.
///
/// Кожна зміна — це новий обʼєкт через [copyWith], тому Bloc завжди
/// бачить, що стан змінився, і UI перемальовується передбачувано.
@immutable
class MachinesState {
  const MachinesState({
    this.status = LoadStatus.loading,
    this.machines = const [],
    this.cachedAt,
    this.error,
    this.realtime = RealtimeStatus.disconnected,
    this.lastUpdate,
  });

  final LoadStatus status;
  final List<Machine> machines;

  /// Не `null`, якщо показано офлайн-дані з кешу.
  final DateTime? cachedAt;
  final String? error;
  final RealtimeStatus realtime;
  final DateTime? lastUpdate;

  int get freeCount =>
      machines.where((machine) => machine.status == MachineStatus.free).length;

  /// Поля-функції дозволяють явно скинути значення в `null`.
  MachinesState copyWith({
    LoadStatus? status,
    List<Machine>? machines,
    DateTime? Function()? cachedAt,
    String? Function()? error,
    RealtimeStatus? realtime,
    DateTime? lastUpdate,
  }) {
    return MachinesState(
      status: status ?? this.status,
      machines: machines ?? this.machines,
      cachedAt: cachedAt != null ? cachedAt() : this.cachedAt,
      error: error != null ? error() : this.error,
      realtime: realtime ?? this.realtime,
      lastUpdate: lastUpdate ?? this.lastUpdate,
    );
  }
}

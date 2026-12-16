import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/models/machine.dart';
import 'package:laundry_hub/domain/models/machine_status_update.dart';
import 'package:laundry_hub/domain/repositories/machine_repository.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';
import 'package:laundry_hub/domain/services/machine_status_service.dart';
import 'package:laundry_hub/logic/load_status.dart';
import 'package:laundry_hub/logic/machines/machines_state.dart';
import 'package:laundry_hub/logic/machines/reconnect_timer.dart';

/// Список машин: REST API (+ офлайн-кеш) і живі оновлення з MQTT.
class MachinesCubit extends Cubit<MachinesState> {
  MachinesCubit(this._repository, this._sensors, this._network)
    : super(const MachinesState());

  final IMachineRepository _repository;
  final IMachineStatusService _sensors;
  final IConnectivityService _network;
  final List<StreamSubscription<Object>> _subs = [];
  final Map<String, MachineStatusUpdate> _live = {};
  late final ReconnectTimer _reconnect = ReconnectTimer(_connectIfOnline);
  List<Machine> _base = const [];

  /// Перше завантаження + підписка на датчики і мережу.
  Future<void> start() async {
    _subs
      ..add(_sensors.status.listen(_onRealtime))
      ..add(_sensors.updates.listen(_onUpdate))
      ..add(_network.onStatusChange.listen(_onNetwork));
    unawaited(_connectIfOnline());
    await refresh();
  }

  /// Запит до сервера (pull-to-refresh, «Спробувати ще»).
  Future<void> refresh() async {
    _emit(state.copyWith(status: LoadStatus.loading, error: () => null));
    try {
      final result = await _repository.getAll();
      _base = result.machines;
      _live.clear();
      _emit(
        state.copyWith(
          status: LoadStatus.loaded,
          machines: _base,
          cachedAt: () => result.cachedAt,
        ),
      );
    } on DataException catch (error) {
      _emit(
        state.copyWith(status: LoadStatus.failure, error: () => error.message),
      );
    }
  }

  void _onUpdate(MachineStatusUpdate update) {
    _live[update.machineId] = update;
    _emit(
      state.copyWith(
        machines: _base.withUpdates(_live),
        lastUpdate: DateTime.now(),
      ),
    );
  }

  void _onRealtime(RealtimeStatus status) {
    _emit(state.copyWith(realtime: status));
    if (status == RealtimeStatus.disconnected) _reconnect.schedule();
  }

  void _onNetwork(bool online) {
    if (online && state.realtime == RealtimeStatus.disconnected) {
      unawaited(_connectIfOnline());
    }
  }

  Future<void> _connectIfOnline() async {
    if (!isClosed && await _network.isOnline()) await _sensors.connect();
  }

  void _emit(MachinesState newState) {
    if (!isClosed) emit(newState);
  }

  /// Закриваємо підписки, таймер і MQTT-зʼєднання.
  @override
  Future<void> close() async {
    _reconnect.cancel();
    for (final sub in _subs) {
      await sub.cancel();
    }
    _sensors.disconnect();
    return super.close();
  }
}

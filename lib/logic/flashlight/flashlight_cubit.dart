import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/services/flashlight_service.dart';

/// Стан ліхтарика. [error] — повідомлення, якщо його не вдалося
/// увімкнути (непідтримувана платформа, немає спалаху).
@immutable
class FlashlightState {
  const FlashlightState({this.isOn = false, this.error});

  final bool isOn;
  final String? error;
}

/// Easter egg: перемикання ліхтарика з профілю.
class FlashlightCubit extends Cubit<FlashlightState> {
  FlashlightCubit(this._service) : super(const FlashlightState());

  final IFlashlightService _service;

  Future<void> toggle() async {
    try {
      final isOn = await _service.toggle();
      _emit(FlashlightState(isOn: isOn));
    } on FlashlightUnavailableException catch (e) {
      _emit(FlashlightState(isOn: state.isOn, error: e.message));
    }
  }

  void _emit(FlashlightState newState) {
    if (!isClosed) emit(newState);
  }
}

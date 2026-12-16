import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';

/// Стан мережі: `true` — онлайн, `false` — офлайн.
class NetworkCubit extends Cubit<bool> {
  NetworkCubit(this._network) : super(true) {
    _subscription = _network.onStatusChange.listen(_update);
    unawaited(_network.isOnline().then(_update));
  }

  final IConnectivityService _network;
  late final StreamSubscription<bool> _subscription;

  void _update(bool online) {
    if (!isClosed) emit(online);
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

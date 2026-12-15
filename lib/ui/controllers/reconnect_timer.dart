import 'dart:async';

/// Планує повторну спробу підключення до датчиків через [delay].
class ReconnectTimer {
  ReconnectTimer(this._reconnect, {this.delay = const Duration(seconds: 5)});

  final Future<void> Function() _reconnect;
  final Duration delay;
  Timer? _timer;

  void schedule() {
    _timer?.cancel();
    _timer = Timer(delay, () => unawaited(_reconnect()));
  }

  void cancel() => _timer?.cancel();
}

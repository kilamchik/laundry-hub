import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:laundry_hub/domain/services/connectivity_service.dart';

/// Реалізація [IConnectivityService] на базі плагіна connectivity_plus.
class ConnectivityPlusService implements IConnectivityService {
  ConnectivityPlusService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  @override
  Future<bool> isOnline() async {
    return _hasNetwork(await _connectivity.checkConnectivity());
  }

  @override
  Stream<bool> get onStatusChange =>
      _connectivity.onConnectivityChanged.map(_hasNetwork).distinct();
}

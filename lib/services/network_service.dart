import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkStatus { connected, wifi, cellular, disconnected }

class NetworkService {
  static final NetworkService _instance = NetworkService._internal();
  factory NetworkService() => _instance;
  NetworkService._internal();

  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _subscription;

  final StreamController<NetworkStatus> _networkStatusController =
      StreamController<NetworkStatus>.broadcast();

  NetworkStatus _currentStatus = NetworkStatus.connected;

  NetworkStatus get currentStatus => _currentStatus;

  Stream<NetworkStatus> get onStatusChanged => _networkStatusController.stream;

  Future<void> initialize() async {
    final result = await _connectivity.checkConnectivity();
    _updateStatus(result);

    _subscription = _connectivity.onConnectivityChanged.listen(_updateStatus);
  }

  void _updateStatus(List<ConnectivityResult> data) {
    ConnectivityResult result = data.first;
    NetworkStatus status;
    switch (result) {
      case ConnectivityResult.wifi:
        status = NetworkStatus.wifi;
        break;
      case ConnectivityResult.mobile:
        status = NetworkStatus.cellular;
        break;
      case ConnectivityResult.none:
        status = NetworkStatus.disconnected;
        break;
      default:
        status = NetworkStatus.connected;
    }

    if (_currentStatus != status) {
      _currentStatus = status;
      _networkStatusController.add(status);
    }
  }

  bool get isConnected => _currentStatus != NetworkStatus.disconnected;

  bool get isWifi => _currentStatus == NetworkStatus.wifi;

  bool get isCellular => _currentStatus == NetworkStatus.cellular;

  void dispose() {
    _subscription.cancel();
    _networkStatusController.close();
  }
}

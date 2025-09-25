import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  static ConnectivityService get instance => _instance;

  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  Stream<bool> get connectivityStream => _connectivity.onConnectivityChanged
      .map((ConnectivityResult result) {
    _isConnected = result == ConnectivityResult.mobile || result == ConnectivityResult.wifi;
    return _isConnected;
  });

  Future<bool> checkConnectivity() async {
    try {
      final ConnectivityResult result = await _connectivity.checkConnectivity();
      _isConnected = result == ConnectivityResult.mobile || result == ConnectivityResult.wifi;
      return _isConnected;
    } catch (e) {
      print('Error checking connectivity: $e');
      return false;
    }
  }

  void startListening() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (ConnectivityResult result) {
        _isConnected = result == ConnectivityResult.mobile || result == ConnectivityResult.wifi;
        print('Internet connection status: $_isConnected');
      },
    );
  }

  void stopListening() {
    _connectivitySubscription?.cancel();
  }

  void dispose() {
    stopListening();
  }
}
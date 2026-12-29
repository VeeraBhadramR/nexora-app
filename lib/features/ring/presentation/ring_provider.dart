import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum RingStatus { idle, scanning, connecting, connected, disconnected }

class RingState {
  final RingStatus status;
  final List<ScanResult> scanResults;
  final BluetoothDevice? connectedDevice;
  final int? batteryLevel;
  final String? lastGesture;
  final String? error;

  const RingState({
    this.status = RingStatus.idle,
    this.scanResults = const [],
    this.connectedDevice,
    this.batteryLevel,
    this.lastGesture,
    this.error,
  });

  RingState copyWith({
    RingStatus? status,
    List<ScanResult>? scanResults,
    BluetoothDevice? connectedDevice,
    int? batteryLevel,
    String? lastGesture,
    String? error,
  }) =>
      RingState(
        status: status ?? this.status,
        scanResults: scanResults ?? this.scanResults,
        connectedDevice: connectedDevice ?? this.connectedDevice,
        batteryLevel: batteryLevel ?? this.batteryLevel,
        lastGesture: lastGesture ?? this.lastGesture,
        error: error,
      );
}

class RingNotifier extends StateNotifier<RingState> {
  StreamSubscription? _scanSub;
  StreamSubscription? _connectionSub;
  StreamSubscription? _gestureSub;

  RingNotifier() : super(const RingState());

  Future<void> startScan() async {
    final btState = await FlutterBluePlus.adapterState.first;
    if (btState != BluetoothAdapterState.on) {
      state = state.copyWith(error: 'Bluetooth is off. Please enable it.');
      return;
    }

    state = state.copyWith(status: RingStatus.scanning, scanResults: [], error: null);

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));

    _scanSub?.cancel();
    _scanSub = FlutterBluePlus.scanResults.listen((results) {
      // Show all devices with a name
      final named = results.where((r) => r.device.platformName.isNotEmpty).toList();
      state = state.copyWith(scanResults: named);
    });

    await Future.delayed(const Duration(seconds: 10));
    await FlutterBluePlus.stopScan();
    if (state.status == RingStatus.scanning) {
      state = state.copyWith(status: RingStatus.idle);
    }
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    _scanSub?.cancel();
    state = state.copyWith(status: RingStatus.idle);
  }

  Future<void> connect(BluetoothDevice device) async {
    state = state.copyWith(status: RingStatus.connecting, error: null);
    try {
      await device.connect(timeout: const Duration(seconds: 10));
      state = state.copyWith(status: RingStatus.connected, connectedDevice: device);

      _connectionSub?.cancel();
      _connectionSub = device.connectionState.listen((s) {
        if (s == BluetoothConnectionState.disconnected) {
          _gestureSub?.cancel();
          state = state.copyWith(
            status: RingStatus.disconnected,
            connectedDevice: null,
            batteryLevel: null,
          );
        }
      });

      await _discoverAndSubscribe(device);
    } catch (e) {
      state = state.copyWith(status: RingStatus.idle, error: 'Connection failed: $e');
    }
  }

  Future<void> _discoverAndSubscribe(BluetoothDevice device) async {
    try {
      final services = await device.discoverServices();
      for (final service in services) {
        for (final char in service.characteristics) {
          // Battery characteristic (standard UUID 0x2A19)
          if (char.uuid.toString().toLowerCase().contains('2a19')) {
            if (char.properties.read) {
              final val = await char.read();
              if (val.isNotEmpty) state = state.copyWith(batteryLevel: val[0]);
            }
          }
          // Gesture / notify characteristic
          if (char.properties.notify) {
            await char.setNotifyValue(true);
            _gestureSub?.cancel();
            _gestureSub = char.onValueReceived.listen((data) {
              if (data.isNotEmpty) {
                final gesture = _decodeGesture(data[0]);
                state = state.copyWith(lastGesture: gesture);
              }
            });
          }
        }
      }
    } catch (_) {}
  }

  String _decodeGesture(int code) {
    switch (code) {
      case 0x01: return 'Single Tap';
      case 0x02: return 'Double Tap';
      case 0x03: return 'Long Press';
      case 0x04: return 'Triple Tap';
      default:   return 'Unknown (0x${code.toRadixString(16)})';
    }
  }

  Future<void> disconnect() async {
    await state.connectedDevice?.disconnect();
    _gestureSub?.cancel();
    _connectionSub?.cancel();
    state = state.copyWith(
      status: RingStatus.idle,
      connectedDevice: null,
      batteryLevel: null,
      lastGesture: null,
    );
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _connectionSub?.cancel();
    _gestureSub?.cancel();
    super.dispose();
  }
}

final ringProvider = StateNotifierProvider<RingNotifier, RingState>(
  (_) => RingNotifier(),
);

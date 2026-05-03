import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Generic Bluetooth (RFCOMM / SPP) printer client.
///
/// Reuses the same native MethodChannel as [SunmiPrinterService] because the
/// underlying transport is identical — only the target MAC differs. The
/// inbuilt-printer flow connects to a fixed (saved) MAC; this service
/// connects to whatever MAC the print job specifies (per kitchen / job).
class BluetoothPrinterService {
  static const _channel = MethodChannel('com.signsolsa.reztra/sunmi_printer');

  /// Watchdog cadence — short enough to recover from a sleep-induced drop
  /// before the user notices, long enough to be light on battery / radio.
  static const Duration _watchdogInterval = Duration(seconds: 20);

  static final BluetoothPrinterService _instance =
      BluetoothPrinterService._();
  BluetoothPrinterService._();
  factory BluetoothPrinterService() => _instance;

  String? _currentAddress;
  String? get currentAddress => _currentAddress;

  Timer? _watchdog;
  bool _reconnecting = false;

  /// Requests the Android 12+ BLUETOOTH_CONNECT runtime permission. On older
  /// Android (≤ API 30) this returns granted automatically because the
  /// install-time BLUETOOTH permission already covers paired-device access.
  Future<bool> ensurePermissions() async {
    final status = await Permission.bluetoothConnect.request();
    return status.isGranted;
  }

  Future<bool> isAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Returns true when the Android Bluetooth adapter exists and is turned on.
  /// Use this to give the user a "turn on Bluetooth" prompt before listing
  /// paired devices instead of showing a misleading empty list.
  Future<bool> isBluetoothEnabled() async {
    try {
      return await _channel.invokeMethod<bool>('isBluetoothEnabled') ?? false;
    } on PlatformException {
      return false;
    }
  }

  Future<List<Map<String, String>>> getPairedDevices() async {
    if (!await ensurePermissions()) return [];
    try {
      final raw =
          await _channel.invokeMethod<List<dynamic>>('getPairedDevices') ?? [];
      return raw
          .whereType<Map>()
          .map(
            (e) => {
              'name': e['name'] as String,
              'address': e['address'] as String,
            },
          )
          .toList();
    } on PlatformException {
      return [];
    }
  }

  Future<void> connectBluetooth(String address) async {
    if (!await ensurePermissions()) {
      throw Exception('Bluetooth permission denied');
    }
    await _channel.invokeMethod<void>('connectBluetooth', {'address': address});
    _currentAddress = address;
    _startWatchdog();
  }

  Future<void> disconnectBluetooth() async {
    _stopWatchdog();
    try {
      await _channel.invokeMethod<void>('disconnectBluetooth');
    } on PlatformException {
      // Already disconnected
    }
    _currentAddress = null;
  }

  /// Forces an immediate connection-health check; reconnects if the socket has
  /// dropped. Safe to call frequently (e.g. on app-resume) — concurrent calls
  /// are coalesced via [_reconnecting].
  Future<void> ensureConnected() async {
    final addr = _currentAddress;
    if (addr == null) return;
    if (_reconnecting) return;
    if (await isAvailable()) return;

    _reconnecting = true;
    try {
      await _channel.invokeMethod<void>('connectBluetooth', {'address': addr});
      dev.log('BT watchdog reconnected: $addr');
    } catch (e) {
      dev.log('BT watchdog reconnect failed: $e');
    } finally {
      _reconnecting = false;
    }
  }

  void _startWatchdog() {
    _watchdog?.cancel();
    _watchdog = Timer.periodic(_watchdogInterval, (_) => ensureConnected());
  }

  void _stopWatchdog() {
    _watchdog?.cancel();
    _watchdog = null;
  }

  /// True only when both the Flutter-side address matches and the native
  /// socket reports ready.
  Future<bool> isConnectedTo(String address) async {
    if (_currentAddress != address) return false;
    return isAvailable();
  }

  Future<void> printRawBytes(Uint8List bytes) async {
    await _channel.invokeMethod<void>('printRawBytes', {'bytes': bytes});
  }
}

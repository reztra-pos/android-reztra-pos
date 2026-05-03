import 'package:flutter/services.dart';

/// Flutter-side client for the Sunmi inbuilt printer MethodChannel bridge.
///
/// Supports two backends transparently:
///  • AIDL service  — T2 variants with `woyou.aidlservice.jiuiv5`
///  • Bluetooth SPP — T2 variants where the inner printer is a paired BT device
///
/// The native layer (MainActivity) decides which backend is active.
/// All methods degrade gracefully on non-Sunmi / non-Android devices.
class SunmiPrinterService {
  static const _channel = MethodChannel('com.signsolsa.reztra/sunmi_printer');

  static final SunmiPrinterService _instance = SunmiPrinterService._();
  SunmiPrinterService._();
  factory SunmiPrinterService() => _instance;

  /// Returns true when any printer backend (AIDL or Bluetooth) is ready.
  Future<bool> isAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Returns all currently paired Bluetooth devices.
  /// Each entry is a map with keys `"name"` and `"address"`.
  Future<List<Map<String, String>>> getPairedDevices() async {
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>('getPairedDevices') ?? [];
      return raw
          .whereType<Map>()
          .map((e) => {'name': e['name'] as String, 'address': e['address'] as String})
          .toList();
    } on PlatformException {
      return [];
    }
  }

  /// Connects to the Bluetooth printer at [address] (MAC format `AA:BB:CC:DD:EE:FF`).
  /// Throws [PlatformException] on failure.
  Future<void> connectBluetooth(String address) async {
    await _channel.invokeMethod<void>('connectBluetooth', {'address': address});
  }

  /// Disconnects the active Bluetooth socket.
  Future<void> disconnectBluetooth() async {
    try {
      await _channel.invokeMethod<void>('disconnectBluetooth');
    } on PlatformException {
      // Ignore — already disconnected
    }
  }

  /// Sends raw ESC/POS [bytes] to the printer (AIDL or Bluetooth, whichever is active).
  /// Throws [PlatformException] on failure.
  Future<void> printRawBytes(Uint8List bytes) async {
    await _channel.invokeMethod<void>('printRawBytes', {'bytes': bytes});
  }
}

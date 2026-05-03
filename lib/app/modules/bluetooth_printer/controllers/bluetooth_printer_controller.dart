import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos_web_view/app/services/bluetooth_printer_service.dart';
import 'package:pos_web_view/app/services/storage_service.dart';

/// Manual setup screen controller for the generic external Bluetooth printer.
/// Writes the chosen MAC to [StorageService.saveDefaultBluetoothPrinterAddress]
/// so that print jobs without a `share_name` can fall back to it silently.
class BluetoothPrinterController extends GetxController {
  final _bt = BluetoothPrinterService();
  final _storage = Get.find<StorageService>();

  final pairedDevices = <Map<String, String>>[].obs;
  final selectedDevice = Rxn<Map<String, String>>();
  final isConnected = false.obs;
  final isLoading = false.obs;
  final statusMessage = 'Tap "Load Devices" to begin.'.obs;

  @override
  void onInit() {
    super.onInit();
    _restoreSavedDevice();
  }

  Future<void> _restoreSavedDevice() async {
    final saved = await _storage.getDefaultBluetoothPrinterAddress();
    if (saved == null || saved.isEmpty) return;

    final connected = await _bt.isConnectedTo(saved);
    isConnected.value = connected;

    statusMessage.value = connected
        ? 'Printer connected ($saved)'
        : 'Saved address: $saved — tap Load Devices then Connect.';
  }

  Future<void> loadDevices() async {
    isLoading.value = true;
    statusMessage.value = 'Loading paired Bluetooth devices...';
    try {
      // Request runtime permission first (Android 12+ requires BLUETOOTH_CONNECT
      // before bondedDevices() returns anything).
      final granted = await _bt.ensurePermissions();
      if (!granted) {
        final permanently =
            await Permission.bluetoothConnect.isPermanentlyDenied;
        statusMessage.value = permanently
            ? 'Bluetooth permission denied.\nOpen App Settings → Permissions and grant "Nearby devices".'
            : 'Bluetooth permission required to list paired printers. Tap Load Devices and grant the permission.';
        pairedDevices.value = [];
        if (permanently) {
          await openAppSettings();
        }
        return;
      }

      // Distinguish "adapter is off" from "no paired devices" so the user
      // gets an actionable message.
      if (!await _bt.isBluetoothEnabled()) {
        pairedDevices.value = [];
        statusMessage.value =
            'Bluetooth is turned off.\nEnable Bluetooth in Android Settings, then refresh.';
        return;
      }

      final devices = await _bt.getPairedDevices();
      pairedDevices.value = devices;

      if (devices.isEmpty) {
        statusMessage.value =
            'No paired devices found.\nGo to Android Settings → Bluetooth and pair the printer first.';
      } else {
        // Pre-select the saved default if present, otherwise first device.
        final saved = await _storage.getDefaultBluetoothPrinterAddress();
        Map<String, String>? preselect;
        if (saved != null && saved.isNotEmpty) {
          preselect = devices.firstWhereOrNull((d) => d['address'] == saved);
        }
        selectedDevice.value = preselect ?? devices.first;
        statusMessage.value = 'Select your printer below, then tap Connect.';
      }
    } catch (e) {
      statusMessage.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> connect() async {
    final device = selectedDevice.value;
    if (device == null) {
      Get.snackbar('Select a device', 'Please select a printer first.');
      return;
    }
    isLoading.value = true;
    statusMessage.value = "Connecting to ${device['name']}...";
    try {
      await _bt.connectBluetooth(device['address']!);
      await _storage.saveDefaultBluetoothPrinterAddress(device['address']!);
      isConnected.value = true;
      statusMessage.value = "Connected to ${device['name']}";
      Get.snackbar(
        'Connected',
        'Bluetooth printer ready.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      final message = _friendlyError(e);
      isConnected.value = false;
      statusMessage.value = 'Connection failed: $message';
      Get.snackbar('Error', message);
    } finally {
      isLoading.value = false;
    }
  }

  /// Strips the noisy `PlatformException(...)` wrapper down to just the human
  /// message so the UI doesn't show binder-internal details.
  String _friendlyError(Object e) {
    if (e is PlatformException) return e.message ?? e.code;
    return e.toString();
  }

  Future<void> disconnect() async {
    await _bt.disconnectBluetooth();
    isConnected.value = false;
    statusMessage.value = 'Disconnected.';
  }
}

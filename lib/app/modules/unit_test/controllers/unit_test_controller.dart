import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_web_view/app/services/printer_service_test.dart';
import 'package:pos_web_view/app/services/storage_service.dart';
import 'package:pos_web_view/app/services/sunmi_printer_service.dart';
import 'package:pos_web_view/app/services/test_bytes.dart';

class UnitTestController extends GetxController {
  final PrinterServiceTest _printerService = PrinterServiceTest();
  final _sunmiPrinter = SunmiPrinterService();

  final sunmiAvailable = false.obs;
  final sunmiStatus = 'Not checked'.obs;
  final sunmiConnecting = false.obs;

  // Bluetooth device picker
  final pairedDevices = <Map<String, String>>[].obs;
  final selectedDevice = Rxn<Map<String, String>>();

  final ipAddressController = TextEditingController(text: '192.168.31.242');
  final portController = TextEditingController(text: '9100');

  final ipAddress = '192.168.31.242'.obs;
  final port = '9100'.obs;
  final isConnected = false.obs;
  final statusMessage = ''.obs;

  final demoBytesController = TextEditingController(text: testBytes);
  // ─── Debug preview ────────────────────────────────────────────────────────

  /// In debug mode, renders [pngBytes] in a scrollable full-screen dialog
  /// with a label showing the receipt [type]. No printer required.
  void _showReceiptPreview(Uint8List pngBytes, String type) {
    Get.dialog(
      Scaffold(
        backgroundColor: Colors.black87,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(
            '🖨️ Preview — $type',
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: Get.back,
          ),
        ),
        body: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: SingleChildScrollView(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Image.memory(pngBytes, fit: BoxFit.fitWidth),
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  void onInit() {
    super.onInit();
    ipAddressController.addListener(
      () => ipAddress.value = ipAddressController.text,
    );
    portController.addListener(() => port.value = portController.text);
  }

  @override
  void onClose() {
    ipAddressController.dispose();
    portController.dispose();
    demoBytesController.dispose();
    super.onClose();
  }

  Future<void> connect() async {
    try {
      statusMessage.value = 'Connecting...';
      int portNum = int.tryParse(port.value) ?? 9100;
      await _printerService.connect(ipAddress.value, portNum);
      isConnected.value = true;
      statusMessage.value = 'Connected to ${ipAddress.value}';
      Get.snackbar('Success', 'Connected to printer');
    } catch (e) {
      isConnected.value = false;
      statusMessage.value = 'Error: $e';
      Get.snackbar('Error', 'Failed to connect: $e');
    }
  }

  Future<void> disconnect() async {
    await _printerService.disconnect();
    isConnected.value = false;
    statusMessage.value = 'Disconnected';
  }

  Future<void> printDemoReceipt() async {
    if (!isConnected.value) {
      Get.snackbar('Error', 'Printer not connected. Please connect first.');
      return;
    }

    try {
      statusMessage.value = 'Printing Demo Receipt...';
      await _printerService.printDemoReceiptRaw();
      statusMessage.value = 'Demo Receipt print command sent';
      Get.snackbar('Success', 'Demo receipt request sent to printer');
    } catch (e) {
      statusMessage.value = 'Print Error: $e';
      Get.snackbar('Error', 'Failed to print demo receipt: $e');
    }
  }

  Future<void> printDemoBytes() async {
    final bytesStr = demoBytesController.text.trim();
    if (bytesStr.isEmpty) {
      Get.snackbar('Alert', 'Please enter some demo bytes first.');
      return;
    }

    // ── Debug: render PNG and show preview dialog ──
    if (kDebugMode) {
      try {
        final png = await _printerService.buildDemoBytesPreview(bytesStr);
        _showReceiptPreview(png, 'Raw Demo Bytes');
      } catch (e) {
        Get.snackbar('Preview Error', '$e');
      }
      return;
    }

    if (!isConnected.value) {
      Get.snackbar('Error', 'Printer not connected. Please connect first.');
      return;
    }

    try {
      statusMessage.value = 'Printing Demo Bytes...';
      await _printerService.printDemoBytesRaw(bytesStr);
      statusMessage.value = 'Demo Bytes print sent successfully';
      Get.snackbar('Success', 'Demo Bytes sent to printer');
    } catch (e) {
      statusMessage.value = 'Print Error: $e';
      Get.snackbar('Error', 'Failed to print demo bytes: $e');
    }
  }

  Future<void> printArabicTest() async {
    // ── Debug: render PNG and show preview dialog ──
    if (kDebugMode) {
      try {
        final png = await _printerService.buildArabicTestPreview();
        _showReceiptPreview(png, 'Arabic Test (CP864)');
      } catch (e) {
        Get.snackbar('Preview Error', '$e');
      }
      return;
    }

    // ── Release: connect and print ──
    if (!isConnected.value) {
      Get.snackbar('Error', 'Printer not connected. Please connect first.');
      return;
    }

    try {
      statusMessage.value = 'Printing Arabic Test (CP864)...';
      await _printerService.printArabicTestRaw();
      statusMessage.value = 'Arabic test print sent';
      Get.snackbar(
        'Success',
        'Arabic test sent — check if letters are correct',
      );
    } catch (e) {
      statusMessage.value = 'Print Error: $e';
      Get.snackbar('Error', 'Failed to print: $e');
    }
  }

  // ─── Sunmi inbuilt printer (Bluetooth SPP) ──────────────────────────────────

  /// Loads all paired Bluetooth devices for the device picker.
  Future<void> loadPairedDevices() async {
    sunmiStatus.value = 'Loading paired devices...';
    try {
      final devices = await _sunmiPrinter.getPairedDevices();
      pairedDevices.value = devices;
      if (devices.isEmpty) {
        sunmiStatus.value =
            'No paired Bluetooth devices found.\nPair the inner printer in Android Settings first.';
      } else {
        sunmiStatus.value = 'Select the inner printer below, then tap Connect.';
        // Auto-select any device whose name contains "inner"
        final inner = devices.firstWhereOrNull(
          (d) => (d['name'] ?? '').toLowerCase().contains('inner'),
        );
        if (inner != null) selectedDevice.value = inner;
      }
    } catch (e) {
      sunmiStatus.value = 'Error loading devices: $e';
    }
  }

  /// Connects to the currently [selectedDevice] via Bluetooth SPP.
  Future<void> connectSunmi() async {
    final device = selectedDevice.value;
    if (device == null) {
      Get.snackbar(
        'Select device',
        'Please select a printer from the list first.',
      );
      return;
    }
    sunmiConnecting.value = true;
    sunmiStatus.value = "Connecting to ${device['name']}...";
    try {
      await _sunmiPrinter.connectBluetooth(device['address']!);
      sunmiAvailable.value = true;
      sunmiStatus.value = "Connected to ${device['name']}";
      // Persist address so the app auto-connects on next launch
      await Get.find<StorageService>().saveInbuiltPrinterAddress(device['address']!);
    } catch (e) {
      sunmiAvailable.value = false;
      sunmiStatus.value = 'Connect failed: $e';
      Get.snackbar('Error', 'Could not connect: $e');
    } finally {
      sunmiConnecting.value = false;
    }
  }

  /// Disconnects the active Bluetooth printer connection.
  Future<void> disconnectSunmi() async {
    await _sunmiPrinter.disconnectBluetooth();
    sunmiAvailable.value = false;
    sunmiStatus.value = 'Disconnected';
  }

  Future<void> printSunmiTest() async {
    if (!sunmiAvailable.value) {
      Get.snackbar('Error', 'Printer not connected. Connect first.');
      return;
    }
    final bytesStr = demoBytesController.text.trim();
    try {
      sunmiStatus.value = 'Printing via inbuilt...';
      if (bytesStr.isNotEmpty) {
        await _printerService.printDemoBytesViaInbuilt(bytesStr, _sunmiPrinter);
      } else {
        await _printerService.printTestPageViaInbuilt(_sunmiPrinter);
      }
      sunmiStatus.value = 'Print sent successfully';
      Get.snackbar('Success', 'Print sent to inbuilt printer');
    } catch (e) {
      sunmiStatus.value = 'Print error: $e';
      Get.snackbar('Error', '$e');
    }
  }

  Future<void> printMixedReceipt() async {
    // ── Debug: render PNG and show preview dialog ──
    if (kDebugMode) {
      try {
        final png = await _printerService.buildMixedImagePreview();
        _showReceiptPreview(png, 'Mixed Image Receipt');
      } catch (e) {
        Get.snackbar('Preview Error', '$e');
      }
      return;
    }

    // ── Release: connect and print ──
    if (!isConnected.value) {
      Get.snackbar('Error', 'Printer not connected. Please connect first.');
      return;
    }
    try {
      statusMessage.value = 'Printing Mixed Arabic+English Receipt...';
      await _printerService.printMixedImageReceipt();
      statusMessage.value = 'Mixed receipt sent successfully';
      Get.snackbar('Success', 'Mixed receipt printed as image');
    } catch (e) {
      statusMessage.value = 'Print Error: $e';
      Get.snackbar('Error', 'Failed to print: $e');
    }
  }
}

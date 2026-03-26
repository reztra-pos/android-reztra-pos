import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_web_view/app/services/printer_service_test.dart';

class UnitTestController extends GetxController {
  final PrinterServiceTest _printerService = PrinterServiceTest();

  final ipAddressController = TextEditingController(text: '192.168.31.242');
  final portController = TextEditingController(text: '9100');

  final ipAddress = '192.168.31.242'.obs;
  final port = '9100'.obs;
  final isConnected = false.obs;
  final statusMessage = ''.obs;

  final demoBytesController = TextEditingController();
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

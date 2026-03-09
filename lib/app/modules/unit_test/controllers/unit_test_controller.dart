import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_web_view/app/services/printer_service_test.dart';

class UnitTestController extends GetxController {
  final PrinterServiceTest _printerService = PrinterServiceTest();

  final ipAddressController = TextEditingController(text: '192.168.1.100');
  final portController = TextEditingController(text: '9100');

  final ipAddress = '192.168.1.100'.obs;
  final port = '9100'.obs;
  final isConnected = false.obs;
  final statusMessage = ''.obs;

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

  Future<void> printArabicTest() async {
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

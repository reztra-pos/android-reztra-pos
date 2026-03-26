import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_web_view/app/data/models/bill_print_model.dart';
import 'package:pos_web_view/app/data/models/invoice_print_model.dart';
import 'package:pos_web_view/app/data/models/kot_print_model.dart';
import 'package:pos_web_view/app/data/models/universal_print_model.dart';
import '../../../services/printer_service.dart';

class PrinterController extends GetxController {
  final PrinterService printerService = PrinterService();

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
      await printerService.connect(ipAddress.value, portNum);
      isConnected.value = true;
      statusMessage.value = 'Connected to ${ipAddress.value}';
    } catch (e) {
      isConnected.value = false;
      statusMessage.value = 'Error: $e';
    }
  }

  Future<void> disconnect() async {
    await printerService.disconnectAll();
    isConnected.value = false;
    statusMessage.value = 'Disconnected';
  }

  // ─── Connection helpers ───────────────────────────────────────────────────

  /// Connects to [ip]:[portStr] only if the socket is not already open.
  /// Updates [ipAddress], [port], and [isConnected] accordingly.
  Future<bool> _connectIfNeeded(String ip, String portStr) async {
    ipAddress.value = ip;
    port.value = portStr;

    if (printerService.isConnected(ip)) {
      // Socket already open — skip TCP handshake entirely
      isConnected.value = true;
      return true;
    }

    await connect(); // opens socket and sets isConnected
    return isConnected.value;
  }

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

  // ─── KOT ─────────────────────────────────────────────────────────────────

  Future<void> printKot(KotPrintModel kotPrintModel) async {
    await _executePrintKot(kotPrintModel);
  }

  Future<void> _executePrintKot(KotPrintModel kotPrintModel) async {
    if (kotPrintModel.kitchens == null || kotPrintModel.kitchens!.isEmpty) {
      return;
    }

    for (int i = 0; i < kotPrintModel.kitchens!.length; i++) {
      final kitchen = kotPrintModel.kitchens![i];

      if (kitchen.printerInfo?.ipAddress != null &&
          kitchen.printerInfo?.port != null) {
        final stopwatch = Stopwatch()..start();
        // ── Debug: render PNG and show preview dialog ──
        if (kDebugMode) {
          try {
            final png = await printerService.buildKotPreview(kotPrintModel, i);
            _showReceiptPreview(png, 'KOT — ${kitchen.kitchenName ?? ''}');
          } catch (e) {
            debugPrint('Preview Error: $e');
          }
          debugPrint(
            'KOT Preview Time (${kitchen.kitchenName}): ${stopwatch.elapsedMilliseconds / 1000}s',
          );
          continue; // skip actual print for every kitchen in debug
        }

        // ── Release: connect and print ──
        final kitchenIp = kitchen.printerInfo!.ipAddress!;
        final kitchenPort = kitchen.printerInfo!.port!;

        final connected = await _connectIfNeeded(kitchenIp, kitchenPort);
        if (!connected) {
          continue;
        }

        try {
          statusMessage.value = 'Printing KOT for ${kitchen.kitchenName}...';
          await printerService.printKotRaw(kotPrintModel, i);
          statusMessage.value =
              'KOT print command sent for ${kitchen.kitchenName}';
          await Future.delayed(const Duration(milliseconds: 500));
          debugPrint(
            'KOT Print Time (${kitchen.kitchenName}): ${stopwatch.elapsedMilliseconds / 1000}s',
          );
        } catch (e) {
          statusMessage.value =
              'KOT Print Error for ${kitchen.kitchenName}: $e';
        }
      } else {
        debugPrint(
          'Kitchen ${kitchen.kitchenName} has missing printer info and was skipped.',
        );
      }
    }
  }

  // ─── Invoice ──────────────────────────────────────────────────────────────

  void printInvoice(InvoicePrintModel invoicePrintModel) async {
    await _executePrintInvoice(invoicePrintModel);
  }

  Future<void> _executePrintInvoice(InvoicePrintModel invoicePrintModel) async {
    final stopwatch = Stopwatch()..start();
    // ── Debug: render PNG and show preview dialog ──
    // if (kDebugMode) {
    //   try {
    //     final png = await printerService.buildInvoicePreview(invoicePrintModel);
    //     _showReceiptPreview(png, 'Invoice');
    //   } catch (e) {
    //     Get.snackbar('Preview Error', '$e');
    //   }
    //   debugPrint(
    //     'Invoice Preview Time: ${stopwatch.elapsedMilliseconds / 1000}s',
    //   );
    //   return;
    // }

    // ── Release: connect and print ──
    final ip = invoicePrintModel.printDetails!.printerIpAddress!;
    final portStr = invoicePrintModel.printDetails!.printerPort!;

    final connected = await _connectIfNeeded(ip, portStr);
    if (!connected) {
      return;
    }

    // Prewarm logo cache in background while we set up ESC/POS — fire-and-forget
    // final logoUrl = invoicePrintModel.saleInfo?.invoiceLogo;
    // if (logoUrl != null && logoUrl.isNotEmpty) {
    //   unawaited(printerService.prewarmLogoCache(logoUrl));
    // }

    try {
      statusMessage.value = 'Printing invoice...';
      // await printerService.printInvoiceRaw(invoicePrintModel);
      await printerService.printInvoiceBytesRaw(invoicePrintModel);
      statusMessage.value = 'Invoice print command sent';
      debugPrint(
        'Invoice Print Time: ${stopwatch.elapsedMilliseconds / 1000}s',
      );
    } catch (e) {
      statusMessage.value = 'Invoice Print Error: $e';
    }
  }

  // ─── Bill ─────────────────────────────────────────────────────────────────

  void printBill(BillPrintModel billPrintModel) async {
    await _executePrintBill(billPrintModel);
  }

  Future<void> _executePrintBill(BillPrintModel billPrintModel) async {
    final stopwatch = Stopwatch()..start();
    // ── Debug: render PNG and show preview dialog ──
    if (kDebugMode) {
      try {
        final png = await printerService.buildBillPreview(billPrintModel);
        _showReceiptPreview(png, 'Bill');
      } catch (e) {
        debugPrint('Preview Error: $e');
      }
      debugPrint('Bill Preview Time: ${stopwatch.elapsedMilliseconds / 1000}s');
      return;
    }

    // ── Release: connect and print ──
    final ip = billPrintModel.printDetails!.printerIpAddress!;
    final portStr = billPrintModel.printDetails!.printerPort!;

    final connected = await _connectIfNeeded(ip, portStr);
    if (!connected) {
      return;
    }

    // Prewarm logo cache in background while we set up ESC/POS — fire-and-forget
    // final logoUrl = billPrintModel.saleInfo?.invoiceLogo;
    // if (logoUrl != null && logoUrl.isNotEmpty) {
    //   unawaited(printerService.prewarmLogoCache(logoUrl));
    // }

    try {
      statusMessage.value = 'Printing bill...';
      // await printerService.printBillRaw(billPrintModel);
      await printerService.printBillBytesRaw(billPrintModel);
      statusMessage.value = 'Bill print command sent';
      debugPrint('Bill Print Time: ${stopwatch.elapsedMilliseconds / 1000}s');
    } catch (e) {
      statusMessage.value = 'Bill Print Error: $e';
    }
  }

  /// ─── Universal ──────────────────────────────────────────────────────────────

  void printUniversal(UniversalPrintModel universalPrintModel) async {
    await _executePrintUniversal(universalPrintModel);
  }

  Future<void> _executePrintUniversal(
    UniversalPrintModel universalPrintModel,
  ) async {
    // ── Debug: render PNG and show preview dialog ──
    // if (kDebugMode) {
    //   try {

    //   } catch (e) {
    //     debugPrint('Preview Error: $e');
    //   }
    //   return;
    // }

    // ── Release: connect and print ──
    final ip = universalPrintModel.printDetails!.printerIpAddress!;
    final portStr = universalPrintModel.printDetails!.printerPort!;

    final connected = await _connectIfNeeded(ip, portStr);
    if (!connected) {
      return;
    }

    // Prewarm logo cache in background while we set up ESC/POS — fire-and-forget
    // final logoUrl = billPrintModel.saleInfo?.invoiceLogo;
    // if (logoUrl != null && logoUrl.isNotEmpty) {
    //   unawaited(printerService.prewarmLogoCache(logoUrl));
    // }

    try {
      statusMessage.value = 'Printing ...';
      // await printerService.printBillRaw(billPrintModel);
      await printerService.printUniversalBytesRaw(universalPrintModel);
      statusMessage.value = 'Print command sent';
    } catch (e) {
      statusMessage.value = 'Print Error: $e';
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_web_view/app/services/bluetooth_printer_service.dart';
import 'package:pos_web_view/app/services/storage_service.dart';
import 'package:pos_web_view/app/data/models/bill_print_model.dart';
import 'package:pos_web_view/app/data/models/invoice_print_model.dart';
import 'package:pos_web_view/app/data/models/kot_print_model.dart';
import 'package:pos_web_view/app/data/models/universal_print_model.dart';
import 'package:pos_web_view/app/modules/bluetooth_printer/widgets/bluetooth_picker_dialog.dart';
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
  /// For the Sunmi inbuilt printer (ip == 'inbuilt'), skips TCP entirely
  /// and checks whether the AIDL service is bound instead.
  Future<bool> _connectIfNeeded(String ip, String portStr) async {
    // ── Inbuilt Sunmi printer — no TCP socket ──
    if (PrinterService.isInbuilt(ip)) {
      bool available = await printerService.isSunmiAvailable();

      // BT socket may have dropped (screen-off, distance) — try to reconnect
      if (!available) {
        final savedAddress = await Get.find<StorageService>()
            .getInbuiltPrinterAddress();
        if (savedAddress != null && savedAddress.isNotEmpty) {
          try {
            await printerService.reconnectInbuilt(savedAddress);
            available = true;
          } catch (_) {
            available = false;
          }
        }
      }

      isConnected.value = available;
      statusMessage.value = available
          ? 'Inbuilt printer ready'
          : 'Inbuilt printer not available';
      return available;
    }

    // ── TCP/IP network printer — existing path unchanged ──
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

  // ─── IP resolution ───────────────────────────────────────────────────────
  // Falls back to the inbuilt printer when the JSON omits a network address.

  static String _ip(String? jsonIp) => jsonIp ?? 'inbuilt';

  static String _port(String? jsonPort) => jsonPort ?? '0';

  // ─── Bluetooth resolution ────────────────────────────────────────────────

  /// Ensures a Bluetooth printer is connected, using the single saved default
  /// address (set via the manual BT setup screen or the picker). On silent
  /// connect failure — or when no address is saved yet — opens a modal picker
  /// so the user can choose a system-paired device; the chosen MAC is then
  /// persisted as the new default.
  ///
  /// Returns the connected MAC, or `null` if the user canceled.
  Future<String?> _ensureBluetoothConnected() async {
    final bt = BluetoothPrinterService();
    final storage = Get.find<StorageService>();

    final saved = await storage.getDefaultBluetoothPrinterAddress();

    if (saved != null && saved.isNotEmpty) {
      if (await bt.isConnectedTo(saved)) return saved;
      try {
        await bt.connectBluetooth(saved);
        return saved;
      } catch (_) {
        // Fall through to picker
      }
    }

    // Show modal picker — user selects a paired device, dialog connects.
    final picked = await Get.dialog<String>(
      BluetoothPickerDialog(
        expectedAddress: saved,
        title: 'Connect Bluetooth Printer',
      ),
      barrierDismissible: false,
    );
    if (picked == null || picked.isEmpty) return null;

    await storage.saveDefaultBluetoothPrinterAddress(picked);
    return picked;
  }

  // ─── KOT ─────────────────────────────────────────────────────────────────

  Future<void> printKot(KotPrintModel kotPrintModel) async {
    await _executePrintKot(kotPrintModel);
  }

  Future<void> _executePrintKot(KotPrintModel kotPrintModel) async {
    if (kotPrintModel.kitchens == null || kotPrintModel.kitchens!.isEmpty) {
      return;
    }

    // // ── Debug: render PNG preview for each kitchen ──
    // if (kDebugMode) {
    //   for (int i = 0; i < kotPrintModel.kitchens!.length; i++) {
    //     try {
    //       final png = await printerService.buildKotPreview(kotPrintModel, i);
    //       final kitchenName =
    //           kotPrintModel.kitchens![i].kitchenName ?? 'Kitchen ${i + 1}';
    //       _showReceiptPreview(png, 'KOT — $kitchenName');
    //     } catch (e) {
    //       debugPrint('KOT Preview Error: $e');
    //     }
    //   }
    //   return;
    // }

    // ── Per-kitchen routing: bluetooth | network ──
    for (int i = 0; i < kotPrintModel.kitchens!.length; i++) {
      final kitchen = kotPrintModel.kitchens![i];
      final info = kitchen.printerInfo;

      // ── Bluetooth kitchen ──
      if (info?.type == 'bluetooth') {
        final mac = await _ensureBluetoothConnected();
        if (mac == null) {
          statusMessage.value =
              'Bluetooth printer not connected for ${kitchen.kitchenName}';
          continue;
        }

        try {
          statusMessage.value = 'Printing KOT for ${kitchen.kitchenName}...';
          await printerService.printKotRaw(
            kotPrintModel,
            i,
            overrideIp: 'bt:$mac',
          );
          statusMessage.value = 'KOT sent for ${kitchen.kitchenName}';
          await Future.delayed(const Duration(milliseconds: 400));
        } catch (e) {
          statusMessage.value =
              'KOT Print Error for ${kitchen.kitchenName}: $e';
        }
        continue;
      }

      // ── Network kitchen ──
      if (info?.ipAddress == null || info?.port == null) {
        debugPrint(
          'Kitchen ${kitchen.kitchenName} has missing printer info and was skipped.',
        );
        continue;
      }

      final stopwatch = Stopwatch()..start();
      final kitchenIp = info!.ipAddress!;
      final kitchenPort = info.port!;

      final connected = await _connectIfNeeded(kitchenIp, kitchenPort);
      if (!connected) continue;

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
        statusMessage.value = 'KOT Print Error for ${kitchen.kitchenName}: $e';
      } finally {
        await printerService.disconnect(kitchenIp);
      }
    }
  }

  // ─── Invoice ──────────────────────────────────────────────────────────────

  void printInvoice(InvoicePrintModel invoicePrintModel) async {
    await _executePrintInvoice(invoicePrintModel);
  }

  Future<void> _executePrintInvoice(InvoicePrintModel invoicePrintModel) async {
    final stopwatch = Stopwatch()..start();

    // ── Bluetooth path ──
    if (invoicePrintModel.printDetails?.type == 'bluetooth') {
      final mac = await _ensureBluetoothConnected();
      if (mac == null) {
        statusMessage.value = 'Bluetooth printer not connected';
        return;
      }
      try {
        statusMessage.value = 'Printing invoice...';
        await printerService.printInvoiceBytesRaw(
          invoicePrintModel,
          overrideIp: 'bt:$mac',
        );
        statusMessage.value = 'Invoice print command sent';
        debugPrint(
          'Invoice Print Time: ${stopwatch.elapsedMilliseconds / 1000}s',
        );
      } catch (e) {
        statusMessage.value = 'Invoice Print Error: $e';
      }
      return;
    }

    final ip = _ip(invoicePrintModel.printDetails?.printerIpAddress);
    final portStr = _port(invoicePrintModel.printDetails?.printerPort);

    final connected = await _connectIfNeeded(ip, portStr);
    if (!connected) return;

    try {
      statusMessage.value = 'Printing invoice...';
      await printerService.printInvoiceBytesRaw(invoicePrintModel);
      statusMessage.value = 'Invoice print command sent';
      debugPrint(
        'Invoice Print Time: ${stopwatch.elapsedMilliseconds / 1000}s',
      );
    } catch (e) {
      statusMessage.value = 'Invoice Print Error: $e';
    } finally {
      await printerService.disconnect(ip);
    }
  }

  // ─── Bill ─────────────────────────────────────────────────────────────────

  void printBill(BillPrintModel billPrintModel) async {
    await _executePrintBill(billPrintModel);
  }

  Future<void> _executePrintBill(BillPrintModel billPrintModel) async {
    final stopwatch = Stopwatch()..start();
    // ── Debug: render PNG preview ──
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

    // ── Bluetooth path ──
    if (billPrintModel.printDetails?.type == 'bluetooth') {
      final mac = await _ensureBluetoothConnected();
      if (mac == null) {
        statusMessage.value = 'Bluetooth printer not connected';
        return;
      }
      try {
        statusMessage.value = 'Printing bill...';
        await printerService.printBillBytesRaw(
          billPrintModel,
          overrideIp: 'bt:$mac',
        );
        statusMessage.value = 'Bill print command sent';
        debugPrint('Bill Print Time: ${stopwatch.elapsedMilliseconds / 1000}s');
      } catch (e) {
        statusMessage.value = 'Bill Print Error: $e';
      }
      return;
    }

    final ip = _ip(billPrintModel.printDetails?.printerIpAddress);
    final portStr = _port(billPrintModel.printDetails?.printerPort);

    final connected = await _connectIfNeeded(ip, portStr);
    if (!connected) return;

    try {
      statusMessage.value = 'Printing bill...';
      await printerService.printBillBytesRaw(billPrintModel);
      statusMessage.value = 'Bill print command sent';
      debugPrint('Bill Print Time: ${stopwatch.elapsedMilliseconds / 1000}s');
    } catch (e) {
      statusMessage.value = 'Bill Print Error: $e';
    } finally {
      await printerService.disconnect(ip);
    }
  }

  // ─── Universal ────────────────────────────────────────────────────────────

  void printUniversal(UniversalPrintModel universalPrintModel) async {
    await _executePrintUniversal(universalPrintModel);
  }

  Future<void> _executePrintUniversal(
    UniversalPrintModel universalPrintModel,
  ) async {
    // ── Bluetooth path ──
    if (universalPrintModel.printDetails?.type == 'bluetooth') {
      final mac = await _ensureBluetoothConnected();
      if (mac == null) {
        statusMessage.value = 'Bluetooth printer not connected';
        return;
      }
      try {
        statusMessage.value = 'Printing...';
        await printerService.printUniversalBytesRaw(
          universalPrintModel,
          overrideIp: 'bt:$mac',
        );
        statusMessage.value = 'Print command sent';
      } catch (e) {
        statusMessage.value = 'Print Error: $e';
      }
      return;
    }

    final ip = _ip(universalPrintModel.printDetails?.printerIpAddress);
    final portStr = _port(universalPrintModel.printDetails?.printerPort);

    final connected = await _connectIfNeeded(ip, portStr);
    if (!connected) return;

    try {
      statusMessage.value = 'Printing...';
      await printerService.printUniversalBytesRaw(universalPrintModel);
      statusMessage.value = 'Print command sent';
    } catch (e) {
      statusMessage.value = 'Print Error: $e';
    } finally {
      await printerService.disconnect(ip);
    }
  }
}

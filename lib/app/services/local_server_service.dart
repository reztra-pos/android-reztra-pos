import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:get/get.dart' hide Response;
import 'package:pos_web_view/app/data/models/universal_print_model.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_cors_headers/shelf_cors_headers.dart';

import '../data/models/bill_print_model.dart';
import '../data/models/invoice_print_model.dart';
import '../data/models/kot_print_model.dart';
import '../modules/home/controllers/printer_controller.dart';

class LocalServerService extends GetxService {
  HttpServer? _server;
  final int port = 8080;

  // Print Queue to ensure sequential processing
  final StreamController<Map<String, dynamic>> _printQueue =
      StreamController<Map<String, dynamic>>();

  Future<LocalServerService> init() async {
    _startQueueListener();
    await startServer();
    return this;
  }

  void _startQueueListener() {
    _printQueue.stream
        .asyncMap((data) async {
          // Print the incoming data here where 'data' is in scope
          log("incoming data: $data");
          await _handlePrintRequest(data);
        })
        .listen((_) {
          log("Print request from queue processed.");
        }, onError: (e) => log("Error in print queue: $e"));
  }

  Future<void> startServer() async {
    final router = Router();

    // Health check endpoint
    router.get('/health', (Request request) {
      return Response.ok(
        jsonEncode({'status': 'ok', 'message': 'Print Server is alive'}),
      );
    });

    // Printer Status endpoint
    router.get('/status', (Request request) {
      final printerController = Get.find<PrinterController>();
      return Response.ok(
        jsonEncode({
          'connected': printerController.isConnected.value,
          'status': printerController.statusMessage.value,
        }),
      );
    });

    // Print endpoint
    router.post('/print', (Request request) async {
      try {
        // Parse JSON
        final payload = await request.readAsString();
        final data = jsonDecode(payload) as Map<String, dynamic>;

        // Add to queue
        _printQueue.add(data);

        return Response.ok(
          jsonEncode({
            'status': 'success',
            'message': 'Print command added to queue',
          }),
        );
      } catch (e) {
        log("LocalServer error: $e");
        return Response.internalServerError(
          body: jsonEncode({'status': 'error', 'message': e.toString()}),
        );
      }
    });

    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(corsHeaders())
        .addHandler(router.call);

    try {
      _server = await io.serve(handler, InternetAddress.anyIPv4, port);
      log(
        'Local HTTP Server running on IP: ${_server!.address.address}, Port: ${_server!.port}',
      );
    } catch (e) {
      log('Failed to start Local HTTP Server: $e');
    }
  }

  Future<void> _handlePrintRequest(Map<String, dynamic> data) async {
    // Model construction + printing must happen on the main thread
    // because PrinterService uses socket I/O & GetX.

    // Ensure PrinterController is available
    // if (!Get.isRegistered<PrinterController>()) {
    //   Get.lazyPut<PrinterController>(() => PrinterController());
    // }
    final printerController = Get.find<PrinterController>();

    final type = data['type'] as String?;
    final payload = data['data'] as Map<String, dynamic>? ?? {};

    switch (type) {
      case 'kot':
        log("kot: $payload");
        final kotPrintModel = KotPrintModel.fromJson(payload);
        await printerController.printKot(kotPrintModel);
        break;
      case 'invoice':
        log("invoice: $payload");
        final invoicePrintModel = InvoicePrintModel.fromJson(payload);
        // Resolve images beforehand
        // printerController.printerService.resolveLogoImage(
        //   invoicePrintModel.saleInfo?.invoiceLogo,
        //   targetWidth: 280,
        // );
        // printerController.printerService.resolveBase64Image(
        //   invoicePrintModel.saleInfo?.qrCode,
        //   targetWidth: 300,
        // );
        printerController.printInvoice(invoicePrintModel);
        break;
      case 'bill':
        log("bill: $payload");
        final billPrintModel = BillPrintModel.fromJson(payload);
        // Resolve images beforehand
        // printerController.printerService.resolveLogoImage(
        //   billPrintModel.saleInfo?.invoiceLogo,
        //   targetWidth: 280,
        // );
        printerController.printBill(billPrintModel);
        break;
      default:
        final universalPrintModel = UniversalPrintModel.fromJson(payload);
        printerController.printUniversal(universalPrintModel);
        break;
    }
  }

  Future<void> stopServer() async {
    await _server?.close(force: true);
    await _printQueue.close();
    log('Local HTTP Server stopped');
  }

  @override
  void onClose() {
    stopServer();
    super.onClose();
  }
}

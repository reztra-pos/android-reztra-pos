import 'dart:developer';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_web_view/app/data/models/invoice_print_model.dart';
import 'package:pos_web_view/app/data/models/kot_print_model.dart';
import 'package:pos_web_view/app/data/models/bill_print_model.dart';
import 'package:pos_web_view/app/modules/home/controllers/printer_controller.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import '../../../../app/services/storage_service.dart';
import '../../../../app/routes/app_pages.dart';

/// Top-level function required by [compute] — runs in a background isolate.
/// Only does JSON decoding (no Flutter plugins / Get / UI access here).
Map<String, dynamic> _parsePrintMessage(String rawJson) {
  return jsonDecode(rawJson) as Map<String, dynamic>;
}

class WebViewerController extends GetxController with WidgetsBindingObserver {
  final storageService = Get.find<StorageService>();
  WebViewController? webViewController;

  final tapCount = 0.obs;
  final isInitialized = false.obs;
  final loadingProgress = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initWebView();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && webViewController != null) {
      _hardReloadWebView();
    }
  }

  Future<void> _hardReloadWebView() async {
    log("App resumed. Performing hard reload...");
    isInitialized.value = false;
    await webViewController?.clearCache();
    await webViewController?.clearLocalStorage();
    await webViewController?.reload();
    isInitialized.value = true;
  }

  /// Parses [rawJson] on a background isolate, then constructs the typed model
  /// and dispatches to [PrinterController] back on the main thread.
  Future<void> _handlePrintMessage(String rawJson) async {
    try {
      // Offload JSON parsing to a background isolate — frees the main thread
      // from potentially large/complex JSON decoding.
      final data = await compute(_parsePrintMessage, rawJson);

      // Model construction + printing must happen on the main thread
      // because PrinterService uses socket I/O & GetX.
      Get.lazyPut<PrinterController>(() => PrinterController());
      final printerController = Get.find<PrinterController>();

      final type = data['type'] as String?;
      final payload = data['data'] as Map<String, dynamic>? ?? {};

      switch (type) {
        case 'kot':
          final kotPrintModel = KotPrintModel.fromJson(payload);
          printerController.printKot(kotPrintModel);
          break;
        case 'invoice':
          final invoicePrintModel = InvoicePrintModel.fromJson(payload);
          printerController.printerService.resolveLogoImage(
            invoicePrintModel.saleInfo?.invoiceLogo,
            targetWidth: 280,
          );
          printerController.printerService.resolveBase64Image(
            invoicePrintModel.saleInfo?.qrCode,
            targetWidth: 300,
          );
          printerController.printInvoice(invoicePrintModel);
          break;
        case 'bill':
          final billPrintModel = BillPrintModel.fromJson(payload);
          printerController.printerService.resolveLogoImage(
            billPrintModel.saleInfo?.invoiceLogo,
            targetWidth: 280,
          );

          printerController.printBill(billPrintModel);
          break;
        default:
          if (kDebugMode) log("Unknown print type: $type");
      }
    } catch (e, st) {
      log("Error handling print message: $e", stackTrace: st);
    }
  }

  Future<void> _initWebView() async {
    final url = await storageService.getUrl();

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            loadingProgress.value = progress / 100.0;
          },
          onPageStarted: (String url) {
            loadingProgress.value = 0.0;
          },
          onPageFinished: (String url) async {
            loadingProgress.value = 1.0;
            try {
              await webViewController?.runJavaScript("""
                window.onbeforeunload = null;
                const originalAddEventListener = window.addEventListener;
                window.addEventListener = function() {
                  if (arguments[0] === 'beforeunload') return;
                  originalAddEventListener.apply(this, arguments);
                };
              """);
            } catch (e) {
              log("Error injecting JS: \$e");
            }
          },
          onWebResourceError: (WebResourceError error) {
            Get.snackbar(
              "Connection Error",
              "Failed to load page. Please check your internet connection.",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.redAccent,
              colorText: Colors.white,
            );
          },
        ),
      )
      ..addJavaScriptChannel(
        'PrintChannel',
        onMessageReceived: (JavaScriptMessage message) {
          if (kDebugMode) log("Received from JS: ${message.message}");
          // Fire-and-forget: isolate parse + main-thread dispatch
          _handlePrintMessage(message.message);
        },
      );

    // Hard reset / Clear cache before loading the URL
    await controller.clearCache();
    await controller.clearLocalStorage();

    if (controller.platform is AndroidWebViewController) {
      final androidController = controller.platform as AndroidWebViewController;
      androidController.setOnJavaScriptConfirmDialog((request) async {
        return true;
      });
      androidController.setOnJavaScriptAlertDialog((request) async {});
    } else if (controller.platform is WebKitWebViewController) {
      final iosController = controller.platform as WebKitWebViewController;
      iosController.setOnJavaScriptConfirmDialog((request) async {
        return true;
      });
      iosController.setOnJavaScriptAlertDialog((request) async {});
    }

    await controller.loadRequest(Uri.parse(url));

    webViewController = controller;
    isInitialized.value = true;
  }

  void onHiddenAreaTapped() {
    tapCount.value++;
    if (tapCount.value >= 7) {
      tapCount.value = 0;
      Get.toNamed(Routes.password);
    }

    // Reset tap count after 2 seconds of inactivity
    Future.delayed(const Duration(seconds: 2), () {
      if (tapCount.value > 0) {
        tapCount.value = 0;
      }
    });
  }
}

import 'dart:developer';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_web_view/app/data/models/invoice_print_model.dart';
import 'package:pos_web_view/app/data/models/kot_print_model.dart';
import 'package:pos_web_view/app/data/models/bill_print_model.dart';
import 'package:pos_web_view/app/modules/home/controllers/printer_controller.dart';
import 'package:pos_web_view/app/services/bluetooth_printer_service.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:pos_web_view/app/routes/app_pages.dart';
import '../../../../app/services/storage_service.dart';

/// Top-level function required by [compute] — runs in a background isolate.
/// Only does JSON decoding (no Flutter plugins / Get / UI access here).
Map<String, dynamic> _parsePrintMessage(String rawJson) {
  return jsonDecode(rawJson) as Map<String, dynamic>;
}

class WebViewerController extends GetxController with WidgetsBindingObserver {
  final storageService = Get.find<StorageService>();
  WebViewController? webViewController;

  final isInitialized = false.obs;
  final loadingProgress = 0.0.obs;
  final showSettingsFab = false.obs;

  // Pointer tracking for two-finger swipe
  int _pointerCount = 0;
  double _startX = 0.0;

  void onPointerDown(PointerDownEvent event) {
    _pointerCount++;
    if (_pointerCount == 2) {
      _startX = event.position.dx;
    }
  }

  void onPointerMove(PointerMoveEvent event) {
    if (_pointerCount == 2) {
      // If swiping right-to-left
      if (_startX - event.position.dx > 100) {
        handleTwoFingerSwipe();
        _startX = 0.0; // Reset to prevent multiple triggers in one swipe
      }
    }
  }

  void onPointerUp(PointerEvent event) {
    _pointerCount--;
    if (_pointerCount < 0) _pointerCount = 0;
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    Get.put(PrinterController(), permanent: true);
    _initWebView();
    _autoConnectBluetoothPrinter();
  }

  /// Silently reconnects the saved Bluetooth printer on startup / resume.
  /// Fire-and-forget — failures are logged but ignored so app startup is
  /// never blocked. The watchdog inside [BluetoothPrinterService] takes over
  /// after the first successful connect to keep the socket alive.
  Future<void> _autoConnectBluetoothPrinter() async {
    try {
      final address = await storageService.getDefaultBluetoothPrinterAddress();
      if (address == null || address.isEmpty) return;

      final bt = BluetoothPrinterService();
      if (await bt.isConnectedTo(address)) {
        // Already up — kick the watchdog just in case it stalled.
        await bt.ensureConnected();
        return;
      }
      await bt.connectBluetooth(address);
      log('Bluetooth printer auto-connected: $address');
    } catch (e) {
      log('Bluetooth printer auto-connect failed (non-fatal): $e');
    }
  }

  void handleTwoFingerSwipe() {
    showSettingsFab.value = true;
    Future.delayed(const Duration(seconds: 5), () {
      showSettingsFab.value = false;
    });
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // BT socket often drops while the app is backgrounded — reconnect
      // immediately so the next print doesn't pay the connect latency.
      _autoConnectBluetoothPrinter();
      if (webViewController != null) _hardReloadWebView();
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

      final printerController = Get.find<PrinterController>();

      final type = data['type'] as String?;
      final payload = data['data'] as Map<String, dynamic>? ?? {};

      switch (type) {
        case 'kot':
          final kotPrintModel = KotPrintModel.fromJson(payload);
          printerController.printKot(kotPrintModel);
          break;
        case 'invoice':
          log("invoice: $payload");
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
          log("bill: $payload");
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
    String url = await storageService.getUrl();
    final loginTimestamp = await storageService.getLoginTimestamp();
    final defaultUrl = storageService.getDefaultUrl();

    // 1. Check for expiration (7 days for production, 2 minutes for debug)
    if (url == defaultUrl && loginTimestamp != null) {
      final difference = DateTime.now().difference(loginTimestamp);
      bool isExpired = false;

      if (kDebugMode) {
        // In debug mode, expire after 2 minutes
        if (difference.inDays >= 7) {
          isExpired = true;
          log("DEBUG: Default URL Expired (2 minutes passed).");
        }
      } else {
        // In production, expire after 7 days
        if (difference.inDays >= 7) {
          isExpired = true;
          log("Default URL Expired (7 days passed).");
        }
      }

      if (isExpired) {
        await storageService.saveUrl(defaultUrl);

        // Show support message
        Get.snackbar(
          "Access Expired",
          "Trial Version Expired. Please contact support.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orangeAccent,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );

        // Navigate to password screen
        Future.delayed(const Duration(milliseconds: 500), () {
          Get.offAllNamed(Routes.password);
        });
        return; // Stop initialization as we are navigating away
      }
    }

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            loadingProgress.value = progress / 100.0;
          },
          onPageStarted: (String url) async {
            loadingProgress.value = 0.0;

            final defaultUrl = storageService.getDefaultUrl();

            // 2. Detect if redirected to login page (Logout/Session Expired)
            if (url.toLowerCase().contains("reztra.signsolsa.com") &&
                url.toLowerCase().contains("/authentication/login")) {
              log(
                "REZTRA: Logout/Login page detected. Resetting saved URL and timestamp.",
              );
              await storageService.saveUrl(defaultUrl);
              await storageService.clearLoginTimestamp();
            }
          },
          onPageFinished: (String url) async {
            loadingProgress.value = 1.0;

            // 3. Update login timestamp when successfully on a POS success page (like outlets)
            if (url.toLowerCase().contains("reztra.signsolsa.com") &&
                url.toLowerCase().contains("/outlet/outlets")) {
              log(
                "REZTRA: Successful session activity detected at /Outlet/outlets. Updating 7-day timestamp.",
              );
              await storageService.saveLoginTimestamp(DateTime.now());
            }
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
              "Failed to load page.${error.description}",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.redAccent,
              colorText: Colors.white,
            );
          },
        ),
      );
    // ..addJavaScriptChannel(
    //   'PrintChannel',
    //   onMessageReceived: (JavaScriptMessage message) {
    //     if (kDebugMode) log("Received from JS: ${message.message}");
    //     // Fire-and-forget: isolate parse + main-thread dispatch
    //     _handlePrintMessage(message.message);
    //   },
    // );

    // Hard reset / Clear cache before loading the URL
    await controller.clearCache();
    await controller.clearLocalStorage();

    if (controller.platform is AndroidWebViewController) {
      final androidController = controller.platform as AndroidWebViewController;
      androidController.setMixedContentMode(MixedContentMode.alwaysAllow);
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
}

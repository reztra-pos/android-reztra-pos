import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_web_view/app/routes/app_pages.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../controllers/web_viewer_controller.dart';

class WebViewerView extends GetView<WebViewerController> {
  WebViewerView({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      body: Stack(
        children: [
          SafeArea(
            child: Obx(() {
              if (!controller.isInitialized.value ||
                  controller.webViewController == null) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
                );
              }

              return PopScope(
                canPop: false,
                onPopInvokedWithResult: (didPop, result) async {
                  if (didPop) return;
                  if (await controller.webViewController!.canGoBack()) {
                    controller.webViewController!.goBack();
                  }
                },
                child: Stack(
                  children: [
                    WebViewWidget(controller: controller.webViewController!),
                    // Raw Pointer Listener for 2-finger swipe
                    Listener(
                      behavior: HitTestBehavior.translucent,
                      onPointerDown: controller.onPointerDown,
                      onPointerMove: controller.onPointerMove,
                      onPointerUp: controller.onPointerUp,
                      onPointerCancel: controller.onPointerUp,
                      child: const SizedBox.expand(),
                    ),
                    Obx(() {
                      if (controller.loadingProgress.value < 1.0) {
                        return LinearProgressIndicator(
                          value: controller.loadingProgress.value,
                          color: const Color(0xFF8B5CF6),
                          backgroundColor: Colors.transparent,
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    // Floating Action Button that appears for 5 seconds
                    Obx(() {
                      return AnimatedPositioned(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        bottom: 32,
                        right: controller.showSettingsFab.value ? 24 : -80,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FloatingActionButton(
                              heroTag: "fabAdd",
                              backgroundColor: const Color(0xFF8B5CF6),
                              elevation: 4,
                              onPressed: () =>
                                  Get.toNamed(Routes.bluetoothPrinter),
                              child: const Icon(
                                Icons.print,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 16),
                            FloatingActionButton(
                              heroTag: "fabSettings",
                              backgroundColor: const Color(0xFF8B5CF6),
                              elevation: 4,
                              onPressed: () {
                                Get.toNamed(Routes.password);
                              },
                              child: const Icon(
                                Icons.settings,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

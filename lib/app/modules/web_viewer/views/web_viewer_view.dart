import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../controllers/web_viewer_controller.dart';

class WebViewerView extends GetView<WebViewerController> {
  const WebViewerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  ],
                ),
              );
            }),
          ),
          // Hidden tap area (top right)
          Positioned(
            top: 0,
            right: 0,
            width: 100,
            height: 100,
            child: GestureDetector(
              onTap: controller.onHiddenAreaTapped,
              child: Container(color: Colors.transparent),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_pages.dart';
import '../../../../app/services/storage_service.dart';

class UrlSetupController extends GetxController {
  final urlController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final storageService = Get.find<StorageService>();

  Future<void> saveUrlAndProceed() async {
    if (formKey.currentState!.validate()) {
      String url = urlController.text.trim();

      // Ensure protocol
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'https://$url';
      }

      await storageService.saveUrl(url);
      Get.offAllNamed(Routes.webViewer);
    }
  }

  @override
  void onClose() {
    urlController.dispose();
    super.onClose();
  }
}

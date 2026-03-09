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
      final url = urlController.text.trim();

      // Basic URL validation
      final validUrl = url.startsWith('http://') || url.startsWith('https://')
          ? url
          : 'https://$url';

      await storageService.saveUrl(validUrl);
      Get.offAllNamed(Routes.webViewer);
    }
  }

  @override
  void onClose() {
    urlController.dispose();
    super.onClose();
  }
}

import 'package:get/get.dart';
import '../../../../app/routes/app_pages.dart';
import '../../../../app/services/storage_service.dart';

class SplashController extends GetxController {
  final storageService = Get.find<StorageService>();

  @override
  void onReady() {
    super.onReady();
    _checkInitialState();
  }

  Future<void> _checkInitialState() async {
    // Add artificial delay for splash screen visibility
    await Future.delayed(const Duration(seconds: 2));

    final savedUrl = await storageService.getUrl();

    if (savedUrl.isNotEmpty) {
      Get.offAllNamed(Routes.webViewer);
    } else {
      Get.offAllNamed(Routes.password);
    }
  }
}

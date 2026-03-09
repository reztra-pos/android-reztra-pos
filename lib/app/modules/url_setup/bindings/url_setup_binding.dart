import 'package:get/get.dart';

import '../controllers/url_setup_controller.dart';

class UrlSetupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UrlSetupController>(
      () => UrlSetupController(),
    );
  }
}

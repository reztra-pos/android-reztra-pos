import 'package:get/get.dart';

import '../controllers/unit_test_controller.dart';

class UnitTestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UnitTestController>(
      () => UnitTestController(),
    );
  }
}

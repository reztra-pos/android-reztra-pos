import 'package:get/get.dart';
import '../controllers/bluetooth_printer_controller.dart';

class BluetoothPrinterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BluetoothPrinterController>(() => BluetoothPrinterController());
  }
}

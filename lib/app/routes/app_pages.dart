import 'package:get/get.dart';

import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/bluetooth_printer/bindings/bluetooth_printer_binding.dart';
import '../modules/bluetooth_printer/views/bluetooth_printer_setup_view.dart';
import '../modules/password/bindings/password_binding.dart';
import '../modules/password/views/password_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/unit_test/bindings/unit_test_binding.dart';
import '../modules/unit_test/views/unit_test_view.dart';
import '../modules/url_setup/bindings/url_setup_binding.dart';
import '../modules/url_setup/views/url_setup_view.dart';
import '../modules/web_viewer/bindings/web_viewer_binding.dart';
import '../modules/web_viewer/views/web_viewer_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = Routes.splash;

  static final routes = [
    GetPage(
      name: _Paths.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.password,
      page: () => const PasswordView(),
      binding: PasswordBinding(),
    ),
    GetPage(
      name: _Paths.urlSetup,
      page: () => const UrlSetupView(),
      binding: UrlSetupBinding(),
    ),
    GetPage(
      name: _Paths.webViewer,
      page: () => WebViewerView(),
      binding: WebViewerBinding(),
    ),
    GetPage(
      name: _Paths.unitTest,
      page: () => const UnitTestView(),
      binding: UnitTestBinding(),
    ),
    GetPage(
      name: _Paths.bluetoothPrinter,
      page: () => const BluetoothPrinterSetupView(),
      binding: BluetoothPrinterBinding(),
    ),
  ];
}

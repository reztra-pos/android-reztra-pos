import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';

import 'app/routes/app_pages.dart';
import 'app/services/storage_service.dart';

import 'app/services/local_server_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final double shortestSide =
      ui.PlatformDispatcher.instance.views.first.physicalSize.shortestSide /
      ui.PlatformDispatcher.instance.views.first.devicePixelRatio;

  if (shortestSide >= 600) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  await initServices();
  runApp(const MyApp());
}

Future<void> initServices() async {
  await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => LocalServerService().init());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Signsol",
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}

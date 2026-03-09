import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SplashController());
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/logo.webp', width: Get.width * 0.4),
            const SizedBox(height: 24),
            const Text(
              'Welcome To Signsol',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,

                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(color: Color(0xFF8B5CF6)),
          ],
        ),
      ),
    );
  }
}

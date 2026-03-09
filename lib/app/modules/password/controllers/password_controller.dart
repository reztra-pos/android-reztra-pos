import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_web_view/app/routes/app_pages.dart';

class PasswordController extends GetxController {
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String get generatedPassword {
    final currentDate = DateTime.now();
    final currentDay = currentDate.day;
    final currentMonth = currentDate.month;
    final currentYear = currentDate.year;

    final passwordNum = (currentDay + currentMonth + 39) * currentYear;
    return passwordNum.toString();
  }

  void validatePassword() {
    if (formKey.currentState!.validate()) {
      if (passwordController.text == generatedPassword) {
        // Correct password
        Get.offAllNamed(Routes.urlSetup);
      } else {
        // Incorrect password
        Get.snackbar(
          "Error",
          "Incorrect password. Access blocked.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    }
  }

  @override
  void onClose() {
    passwordController.dispose();
    super.onClose();
  }
}

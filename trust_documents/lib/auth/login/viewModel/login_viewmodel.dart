import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trust_documents/admin/dashboard/view/dashboard_screen.dart';
import 'package:trust_documents/user/home/view/home_sscreen.dart';
import '../../service/auth_service.dart';

class LoginViewModel extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final isLoading = false.obs;

  final AuthService _service = AuthService();

  void loginWithEmail() async {
    try {
      isLoading.value = true;

      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      final result = await _service.signInWithEmail(email, password);

      isLoading.value = false;

      if (result != null) {
        // Show error snackbar
        Get.snackbar(
          'Login Failed',
          result,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
          duration: const Duration(seconds: 3),
        );
      } else {
        // Success
        final user = _service.checkAccess();
        await _service.fetchRole(user!.uid);
        if (_service.isAdmin) {
          Get.offAll(DashboardScreen());
        } else {
          Get.offAll(HomeSscreen());
        }
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'An unexpected error occurred',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      );
    }
  }

  /// Login with Google
  void loginWithGoogle() async {
    try {
      isLoading.value = true;

      final result = await _service.signInWithGoogle();

      isLoading.value = false;

      if (result != null) {
        // Show error snackbar if Google login fails
        Get.snackbar(
          'Login Failed',
          result,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
          duration: const Duration(seconds: 3),
        );
      } else {
        // Success snackbar
        Get.offAll(HomeSscreen());
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'An unexpected error occurred during Google login',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      );
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trust_documents/admin/dashboard/view/dashboard_screen.dart';
import 'package:trust_documents/auth/service/auth_service.dart';
import 'package:trust_documents/user/home/view/home_sscreen.dart';

class SignupViewModel extends GetxController {
  RxString errorMessage = ''.obs;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final AuthService _service = AuthService();
  var isLoading = false.obs;

  void signup() async {
    // ── Client-side validation ──────────────────────────────────────────
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      _showError("All fields are required.");
      return;
    }

    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      _showError("Passwords do not match.");
      return;
    }

    // ── Call service ────────────────────────────────────────────────────
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final String? error = await _service.signUpWithEmail(
        emailController.text.trim(),
        passwordController.text.trim(),
        nameController.text.trim(),
      );

      if (error != null) {
        // Service returned an error message
        _showError(error);
      } else {
        // null means success
        _showSuccess("Account created successfully!");

        Get.offAll(() => HomeSscreen()); // offAll clears back stack
      }
    } catch (e) {
      _showError("Something went wrong. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────
  void _showError(String message) {
    errorMessage.value = message;
    Get.snackbar(
      "Error",
      message,
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 4),
    );
  }

  void _showSuccess(String message) {
    errorMessage.value = '';
    Get.snackbar(
      "Success",
      message,
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
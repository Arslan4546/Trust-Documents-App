import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trust_documents/auth/register/viewModel/sign_up_controller.dart';
import 'package:trust_documents/utils/theme.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final SignupViewModel viewModel = Get.put(SignupViewModel());
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;
    final double u = w / 100;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // ── Decorative background circles ────────────────────
          Positioned(
            top: -h * 0.06,
            right: -w * 0.18,
            child: Container(
              width: w * 0.6,
              height: w * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.blue.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            bottom: -h * 0.05,
            left: -w * 0.2,
            child: Container(
              width: w * 0.5,
              height: w * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.green.withValues(alpha: 0.05),
              ),
            ),
          ),

          // ── Main content ─────────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: u * 6,
                  vertical: u * 4,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Splash logo
                      SizedBox(
                        width: (u * 32).clamp(110.0, 150.0),
                        height: (u * 32).clamp(110.0, 150.0),
                        child: Image.asset(
                          'assets/splash.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(height: h * 0.025),

                      // Title
                      Text(
                        'Create Account',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: (u * 7).clamp(24.0, 32.0),
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      SizedBox(height: u * 2),
                      Text(
                        'Fill in the details below to get started',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: (u * 3.5).clamp(12.0, 15.0),
                          height: 1.5,
                        ),
                      ),

                      SizedBox(height: h * 0.035),

                      // ── Form card ──────────────────────
                      Container(
                        padding: EdgeInsets.all(u * 5.5),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(u * 5),
                          border: Border.all(color: AppColors.border, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.blue.withValues(alpha: 0.06),
                              blurRadius: 24,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Full Name
                            _fieldLabel('Full Name', u),
                            SizedBox(height: u * 2),
                            _formField(
                              controller: viewModel.nameController,
                              hint: 'John Doe',
                              icon: Icons.person_outline_rounded,
                              u: u,
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Name is required';
                                if (v.length < 3)
                                  return 'At least 3 characters';
                                return null;
                              },
                            ),
                            SizedBox(height: u * 4),

                            // Email
                            _fieldLabel('Email Address', u),
                            SizedBox(height: u * 2),
                            _formField(
                              controller: viewModel.emailController,
                              hint: 'you@example.com',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              u: u,
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Email is required';
                                if (!GetUtils.isEmail(v))
                                  return 'Enter a valid email';
                                return null;
                              },
                            ),
                            SizedBox(height: u * 4),

                            // Password
                            _fieldLabel('Password', u),
                            SizedBox(height: u * 2),
                            _passwordField(
                              controller: viewModel.passwordController,
                              hint: '••••••••',
                              obscure: _obscurePassword,
                              toggle: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              u: u,
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Password is required';
                                if (v.length < 6)
                                  return 'At least 6 characters';
                                return null;
                              },
                            ),
                            SizedBox(height: u * 4),

                            // Confirm Password
                            _fieldLabel('Confirm Password', u),
                            SizedBox(height: u * 2),
                            _passwordField(
                              controller: viewModel.confirmPasswordController,
                              hint: '••••••••',
                              obscure: _obscureConfirm,
                              toggle: () => setState(
                                () => _obscureConfirm = !_obscureConfirm,
                              ),
                              u: u,
                              validator: (v) {
                                if (v == null || v.isEmpty)
                                  return 'Please confirm password';
                                if (v != viewModel.passwordController.text)
                                  return 'Passwords do not match';
                                return null;
                              },
                            ),
                            SizedBox(height: u * 6),

                            // Sign Up button
                            _buildSignUpButton(u),
                          ],
                        ),
                      ),

                      SizedBox(height: u * 6),

                      // Back to login
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account?  ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: (u * 3.3).clamp(12.0, 14.0),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Text(
                              'Sign In',
                              style: TextStyle(
                                color: AppColors.blue,
                                fontSize: (u * 3.3).clamp(12.0, 14.0),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: u * 4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Field label ───────────────────────────────────────────
  Widget _fieldLabel(String label, double u) {
    return Text(
      label,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: (u * 3.2).clamp(11.0, 14.0),
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
    );
  }

  // ── Text form field ───────────────────────────────────────
  Widget _formField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required double u,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: (u * 3.8).clamp(13.0, 16.0),
      ),
      decoration: _inputDecoration(hint, icon, u),
    );
  }

  // ── Password form field ───────────────────────────────────
  Widget _passwordField({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback toggle,
    required double u,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: (u * 3.8).clamp(13.0, 16.0),
      ),
      decoration: _inputDecoration(
        hint,
        Icons.lock_outline_rounded,
        u,
        suffix: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: AppColors.textSecondary,
            size: 20,
          ),
          onPressed: toggle,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icon,
    double u, {
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.textMuted),
      prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.bg,
      contentPadding: EdgeInsets.symmetric(
        horizontal: u * 4,
        vertical: u * 3.5,
      ),
      errorStyle: TextStyle(
        color: AppColors.red,
        fontSize: (u * 2.9).clamp(10.0, 12.0),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(u * 3),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(u * 3),
        borderSide: BorderSide(color: AppColors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(u * 3),
        borderSide: BorderSide(color: AppColors.blue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(u * 3),
        borderSide: BorderSide(color: AppColors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(u * 3),
        borderSide: BorderSide(color: AppColors.red, width: 1.5),
      ),
    );
  }

  // ── Sign Up button ────────────────────────────────────────
  Widget _buildSignUpButton(double u) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: (u * 13).clamp(50.0, 60.0),
        child: ElevatedButton(
          onPressed: viewModel.isLoading.value
              ? null
              : () {
                  if (_formKey.currentState!.validate()) {
                    viewModel.signup();
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.blue,
            disabledBackgroundColor: AppColors.blue.withValues(alpha: 0.5),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(u * 3),
            ),
          ),
          child: viewModel.isLoading.value
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Text(
                  'Create Account',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: (u * 4).clamp(14.0, 17.0),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
        ),
      ),
    );
  }
}

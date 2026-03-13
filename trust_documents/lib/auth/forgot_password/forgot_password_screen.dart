import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trust_documents/auth/forgot_password/forgot_password_viewmodel.dart';
import 'package:trust_documents/utils/theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  final ForgotPasswordViewModel viewModel = Get.put(ForgotPasswordViewModel());

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;
    final double u = w / 100;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: AppColors.textPrimary,
            size: (u * 5).clamp(18.0, 22.0),
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -h * 0.08,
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
            bottom: -h * 0.06,
            left: -w * 0.22,
            child: Container(
              width: w * 0.5,
              height: w * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.blue.withValues(alpha: 0.04),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: u * 6,
                  vertical: u * 4,
                ),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Obx(
                      () => viewModel.emailSent.value
                          ? _buildSuccessState(u, h)
                          : _buildFormState(u, h),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Form state ──────────────────────────────────────────────
  Widget _buildFormState(double u, double h) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: h * 0.02),

        // Icon
        Container(
          width: (u * 20).clamp(72.0, 90.0),
          height: (u * 20).clamp(72.0, 90.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.blue.withValues(alpha: 0.1),
            border: Border.all(
              color: AppColors.blue.withValues(alpha: 0.25),
              width: 1.5,
            ),
          ),
          child: Icon(
            Icons.lock_reset_rounded,
            color: AppColors.blue,
            size: (u * 9).clamp(32.0, 42.0),
          ),
        ),

        SizedBox(height: h * 0.035),

        Text(
          'Forgot Password?',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: (u * 6.5).clamp(22.0, 30.0),
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: u * 2.5),
        Text(
          'Enter your registered email and we\'ll\nsend you a password reset link.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: (u * 3.5).clamp(12.0, 15.0),
            height: 1.6,
          ),
        ),

        SizedBox(height: h * 0.05),

        // Card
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
              Text(
                'Email Address',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: (u * 3.2).clamp(11.0, 14.0),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: u * 2),

              // Email field
              TextField(
                controller: viewModel.emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: (u * 3.8).clamp(13.0, 16.0),
                ),
                decoration: InputDecoration(
                  hintText: 'you@example.com',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: AppColors.bg,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: u * 4,
                    vertical: u * 3.5,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(u * 3),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(u * 3),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(u * 3),
                    borderSide: BorderSide(color: AppColors.blue, width: 1.5),
                  ),
                ),
              ),

              SizedBox(height: u * 6),

              // Send button
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: (u * 13).clamp(50.0, 60.0),
                  child: ElevatedButton(
                    onPressed: viewModel.isLoading.value
                        ? null
                        : viewModel.sendResetEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      disabledBackgroundColor: AppColors.blue.withValues(
                        alpha: 0.5,
                      ),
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
                            'Send Reset Link',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: (u * 4).clamp(14.0, 17.0),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: u * 6),

        // Back to login
        GestureDetector(
          onTap: () => Get.back(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.arrow_back_ios_rounded,
                color: AppColors.blue,
                size: (u * 3.5).clamp(12.0, 15.0),
              ),
              SizedBox(width: u * 1.5),
              Text(
                'Back to Sign In',
                style: TextStyle(
                  color: AppColors.blue,
                  fontSize: (u * 3.3).clamp(12.0, 14.0),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: u * 4),
      ],
    );
  }

  // ── Success state ───────────────────────────────────────────
  Widget _buildSuccessState(double u, double h) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: h * 0.08),

        Container(
          width: (u * 22).clamp(80.0, 100.0),
          height: (u * 22).clamp(80.0, 100.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.green.withValues(alpha: 0.1),
            border: Border.all(
              color: AppColors.green.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: Icon(
            Icons.mark_email_read_rounded,
            color: AppColors.green,
            size: (u * 10).clamp(36.0, 48.0),
          ),
        ),

        SizedBox(height: h * 0.04),

        Text(
          'Email Sent!',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: (u * 6.5).clamp(22.0, 30.0),
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: u * 3),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: u * 4),
          child: Text(
            'We\'ve sent a password reset link to\n${viewModel.emailController.text.trim()}\n\nPlease check your inbox and spam folder.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: (u * 3.5).clamp(12.0, 15.0),
              height: 1.7,
            ),
          ),
        ),

        SizedBox(height: h * 0.06),

        // Back to login button
        SizedBox(
          width: double.infinity,
          height: (u * 13).clamp(50.0, 60.0),
          child: ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blue,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(u * 3),
              ),
            ),
            child: Text(
              'Back to Sign In',
              style: TextStyle(
                color: Colors.white,
                fontSize: (u * 4).clamp(14.0, 17.0),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

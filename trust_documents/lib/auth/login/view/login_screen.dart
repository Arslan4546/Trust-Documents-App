import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trust_documents/auth/forgot_password/forgot_password_screen.dart';
import 'package:trust_documents/auth/register/view/register_screen.dart';
import 'package:trust_documents/utils/theme.dart';
import '../viewModel/login_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final LoginViewModel viewModel = Get.put(LoginViewModel());
  bool _obscurePassword = true;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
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
      body: Stack(
        children: [
          // ── Decorative top arc ───────────────────────────────
          Positioned(
            top: -h * 0.08,
            right: -w * 0.18,
            child: Container(
              width: w * 0.65,
              height: w * 0.65,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.blue.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            top: -h * 0.03,
            left: -w * 0.22,
            child: Container(
              width: w * 0.5,
              height: w * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.blue.withValues(alpha: 0.05),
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
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Logo
                        _buildLogo(u),
                        SizedBox(height: h * 0.035),

                        // Title
                        Text(
                          'Welcome Back',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: (u * 7).clamp(24.0, 32.0),
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: u * 2),
                        Text(
                          'Sign in to your account to continue',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: (u * 3.5).clamp(12.0, 15.0),
                            height: 1.5,
                          ),
                        ),

                        SizedBox(height: h * 0.045),

                        // ── Form card ──────────────────────────
                        Container(
                          padding: EdgeInsets.all(u * 5.5),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(u * 5),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1,
                            ),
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
                              // Email
                              _buildFieldLabel('Email Address', u),
                              SizedBox(height: u * 2),
                              _buildTextField(
                                controller: viewModel.emailController,
                                hint: 'you@example.com',
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                u: u,
                              ),
                              SizedBox(height: u * 4),

                              // Password
                              _buildFieldLabel('Password', u),
                              SizedBox(height: u * 2),
                              _buildPasswordField(u),

                              SizedBox(height: u * 2),

                              // Forgot password link
                              Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: () => Get.to(
                                    () => const ForgotPasswordScreen(),
                                  ),
                                  child: Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      color: AppColors.blue,
                                      fontSize: (u * 3.2).clamp(11.0, 13.0),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: u * 6),

                              // Login button
                              _buildLoginButton(u),
                            ],
                          ),
                        ),

                        SizedBox(height: u * 5),

                        // ── Divider ────────────────────────────
                        _buildDivider(u),

                        SizedBox(height: u * 5),

                        // ── Google button ───────────────────────
                        _buildGoogleButton(u),

                        SizedBox(height: u * 6),

                        // ── Sign up link ────────────────────────
                        _buildSignUpRow(u),

                        SizedBox(height: u * 4),
                      ],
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

  // ── Logo ──────────────────────────────────────────────────
  Widget _buildLogo(double u) {
    return SizedBox(
      width: (u * 38).clamp(130.0, 180.0),
      height: (u * 38).clamp(130.0, 180.0),
      child: Image.asset('assets/splash.png', fit: BoxFit.contain),
    );
  }

  // ── Field label ───────────────────────────────────────────
  Widget _buildFieldLabel(String label, double u) {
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

  // ── Text field ────────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required double u,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: (u * 3.8).clamp(13.0, 16.0),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.textMuted),
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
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
          borderSide: BorderSide(color: AppColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(u * 3),
          borderSide: BorderSide(color: AppColors.blue, width: 1.5),
        ),
      ),
    );
  }

  // ── Password field ────────────────────────────────────────
  Widget _buildPasswordField(double u) {
    return TextField(
      controller: viewModel.passwordController,
      obscureText: _obscurePassword,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: (u * 3.8).clamp(13.0, 16.0),
      ),
      decoration: InputDecoration(
        hintText: '••••••••',
        hintStyle: TextStyle(color: AppColors.textMuted),
        prefixIcon: Icon(
          Icons.lock_outline_rounded,
          color: AppColors.textSecondary,
          size: 20,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: AppColors.textSecondary,
            size: 20,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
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
          borderSide: BorderSide(color: AppColors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(u * 3),
          borderSide: BorderSide(color: AppColors.blue, width: 1.5),
        ),
      ),
    );
  }

  // ── Login button ──────────────────────────────────────────
  Widget _buildLoginButton(double u) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: (u * 13).clamp(50.0, 60.0),
        child: ElevatedButton(
          onPressed: viewModel.isLoading.value
              ? null
              : viewModel.loginWithEmail,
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
                  'Sign In',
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

  // ── Divider ───────────────────────────────────────────────
  Widget _buildDivider(double u) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.border, thickness: 1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: u * 3),
          child: Text(
            'or continue with',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: (u * 3).clamp(11.0, 13.0),
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.border, thickness: 1)),
      ],
    );
  }

  // ── Google button ─────────────────────────────────────────
  Widget _buildGoogleButton(double u) {
    return GestureDetector(
      onTap: viewModel.loginWithGoogle,
      child: Container(
        width: double.infinity,
        height: (u * 13).clamp(50.0, 60.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(u * 3),
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.blue.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: (u * 5.5).clamp(20.0, 26.0),
              height: (u * 5.5).clamp(20.0, 26.0),
              child: Image.asset('assets/google_logo.png', fit: BoxFit.contain),
            ),
            SizedBox(width: u * 3),
            Text(
              'Continue with Google',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: (u * 3.8).clamp(13.0, 16.0),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Sign up row ───────────────────────────────────────────
  Widget _buildSignUpRow(double u) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account?  ",
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: (u * 3.3).clamp(12.0, 14.0),
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => SignupScreen())),
          child: Text(
            'Sign Up',
            style: TextStyle(
              color: AppColors.blue,
              fontSize: (u * 3.3).clamp(12.0, 14.0),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

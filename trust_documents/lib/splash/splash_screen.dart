import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/route_manager.dart';
import 'package:get/utils.dart';
import 'package:trust_documents/admin/dashboard/view/dashboard_screen.dart';
import 'package:trust_documents/auth/login/view/login_screen.dart';
import 'package:trust_documents/auth/service/auth_service.dart';
import 'package:trust_documents/user/home/view/home_sscreen.dart';
import 'package:trust_documents/utils/theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  final AuthService service = AuthService();

  late AnimationController _imageController;
  late AnimationController _textController;

  late Animation<double> _imageFade;
  late Animation<double> _imageScale;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _indicatorFade;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    // Splash image: fade + gentle scale-up
    _imageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _imageFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _imageController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
      ),
    );
    _imageScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _imageController, curve: Curves.easeOutCubic),
    );

    // Text & loader: slide up after image
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _textFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.45), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
        );
    _indicatorFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
      ),
    );

    _imageController.forward().then((_) => _textController.forward());
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2800));
    final user = service.checkAccess();
    log(user.toString());
    if (user != null) {
      await service.fetchRole(user.uid);
      log(service.isAdmin.toString());
      if (service.isAdmin) {
        Get.off(() => DashboardScreen());
      } else {
        Get.off(() => HomeSscreen());
      }
    } else {
      Get.off(() => LoginScreen());
    }
  }

  @override
  void dispose() {
    _imageController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;
    final double u = w / 100;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Top decorative arc
            Positioned(
              top: -h * 0.08,
              right: -w * 0.2,
              child: Container(
                width: w * 0.7,
                height: w * 0.7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blue.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              top: -h * 0.04,
              left: -w * 0.25,
              child: Container(
                width: w * 0.55,
                height: w * 0.55,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blue.withValues(alpha: 0.04),
                ),
              ),
            ),

            // Main content — centered
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Splash image
                  ScaleTransition(
                    scale: _imageScale,
                    child: FadeTransition(
                      opacity: _imageFade,
                      child: SizedBox(
                        width: (w * 0.58).clamp(180.0, 280.0),
                        height: (w * 0.58).clamp(180.0, 280.0),
                        child: Image.asset(
                          'assets/splash.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: h * 0.045),

                  // App name + tagline
                  SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _textFade,
                      child: Column(
                        children: [
                          Text(
                            'Trust Documents',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: (u * 6.5).clamp(22.0, 30.0),
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: u * 2),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: u * 4,
                              vertical: u * 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.blue.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(u * 2),
                              border: Border.all(
                                color: AppColors.blue.withValues(alpha: 0.2),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Secure · Reliable · Simple',
                              style: TextStyle(
                                color: AppColors.blue,
                                fontSize: (u * 3.2).clamp(11.0, 14.0),
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom loading indicator
            Positioned(
              bottom: h * 0.06,
              child: FadeTransition(
                opacity: _indicatorFade,
                child: Column(
                  children: [
                    SizedBox(
                      width: (u * 5).clamp(18.0, 24.0),
                      height: (u * 5).clamp(18.0, 24.0),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.blue.withValues(alpha: 0.5),
                      ),
                    ),
                    SizedBox(height: u * 2),
                    Text(
                      'Loading…',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: (u * 3).clamp(11.0, 13.0),
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

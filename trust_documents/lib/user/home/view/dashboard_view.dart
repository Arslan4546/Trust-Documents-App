import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:trust_documents/user/home/viewModel/controller/dashboard_controller.dart';
import 'package:trust_documents/user/home/constants/app_constants.dart';
import 'package:trust_documents/user/home/view/home_view.dart';
import 'package:trust_documents/user/home/view/profile_view.dart';
import 'package:trust_documents/user/home/view/upload_screen.dart';
import 'package:trust_documents/user/home/view/custom_bottom_nav.dart';
import 'package:trust_documents/utils/theme.dart';

/// Main dashboard — uses native Scaffold FAB + BottomAppBar notch
class DashboardView extends StatelessWidget {
  final UserDashboardController controller = Get.put(UserDashboardController());
  final RxInt _selectedIndex = 0.obs;

  DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    final double w = MediaQuery.of(context).size.width;
    final double u = w / 100;

    return Obx(
      () => Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColors.bg,
        appBar: _buildAppBar(context, u),
        body: _buildBody(),

        // ── Native FAB (always reliable tap area) ──────────
        floatingActionButton: _buildFAB(u),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

        // ── BottomAppBar with notch ─────────────────────────
        bottomNavigationBar: CustomBottomNavigationBar(
          selectedIndex: _selectedIndex,
          onHomePressed: () => _selectedIndex.value = AppConstants.homeIndex,
          onProfilePressed: () =>
              _selectedIndex.value = AppConstants.profileIndex,
        ),
      ),
    );
  }

  Widget _buildFAB(double u) {
    final bool isUploadActive =
        _selectedIndex.value == AppConstants.uploadIndex;
    return SizedBox(
      width: (u * 15).clamp(54.0, 66.0),
      height: (u * 15).clamp(54.0, 66.0),
      child: FloatingActionButton(
        onPressed: () => _selectedIndex.value = AppConstants.uploadIndex,
        backgroundColor: isUploadActive ? AppColors.blue : AppColors.blue,
        elevation: 4,
        shape: const CircleBorder(),
        child: Icon(
          Icons.cloud_upload_rounded,
          color: Colors.white,
          size: (u * 7).clamp(24.0, 32.0),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, double u) {
    return AppBar(
      backgroundColor:_selectedIndex.value == AppConstants.profileIndex?AppColors.blue: AppColors.surface,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      title: Obx(
        () => Row(
          children: [
            Container(
              width: (u * 2).clamp(7.0, 10.0),
              height: (u * 2).clamp(7.0, 10.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:_selectedIndex.value == AppConstants.profileIndex? Colors.white:AppColors.blue,
                boxShadow: [
                  BoxShadow(
                    color:_selectedIndex.value == AppConstants.profileIndex?Colors.white.withValues(alpha: 0.35): AppColors.blue.withValues(alpha: 0.35),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            SizedBox(width: u * 2),
            Text(
              _getAppBarTitle(),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: (u * 4.5).clamp(16.0, 20.0),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: u * 4),
          child: Obx(
            () => AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _selectedIndex.value == AppConstants.homeIndex
                  ? _buildDocCountBadge(u)
                  : const SizedBox(width: 40),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDocCountBadge(double u) {
    return Obx(() {
      final count = controller.documents.length;
      return Container(
        key: ValueKey(count),
        padding: EdgeInsets.symmetric(horizontal: u * 2.5, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.blue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.blue.withValues(alpha: 0.35),
            width: 1,
          ),
        ),
        child: Text(
          '$count ${count == 1 ? 'doc' : 'docs'}',
          style: TextStyle(
            color: AppColors.blue,
            fontSize: (u * 3).clamp(11.0, 13.0),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    });
  }

  String _getAppBarTitle() {
    switch (_selectedIndex.value) {
      case AppConstants.homeIndex:
        return AppConstants.myDocuments;
      case AppConstants.uploadIndex:
        return AppConstants.upload;
      default:
        return AppConstants.profile;
    }
  }

  Widget _buildBody() {
    return Obx(() {
      if (_selectedIndex.value == AppConstants.homeIndex) {
        return HomeView(controller: controller);
      } else if (_selectedIndex.value == AppConstants.uploadIndex) {
        return UploadScreen();
      } else {
        return const ProfileView();
      }
    });
  }
}

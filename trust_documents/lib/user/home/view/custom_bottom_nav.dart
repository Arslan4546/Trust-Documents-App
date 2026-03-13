import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trust_documents/user/home/constants/app_constants.dart';
import 'package:trust_documents/utils/theme.dart';

/// Bottom navigation bar — BottomAppBar with CircularNotchedRectangle,
/// fully responsive on all mobile screen sizes.
class CustomBottomNavigationBar extends StatelessWidget {
  final RxInt selectedIndex;
  final VoidCallback onHomePressed;
  final VoidCallback onProfilePressed;

  const CustomBottomNavigationBar({
    required this.selectedIndex,
    required this.onHomePressed,
    required this.onProfilePressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;
    final double u = w / 100;

    // Match FAB diameter defined in dashboard_view + notch margin
    final double fabDiameter = (u * 15).clamp(54.0, 66.0);
    final double notchMargin = (u * 2).clamp(6.0, 10.0);
    final double gapWidth = fabDiameter + notchMargin * 2;

    // Bar height — responsive to screen height
    final double barHeight = (h * 0.082).clamp(58.0, 76.0);

    return Obx(
      () => BottomAppBar(
        color: AppColors.surface,
        elevation: 8,
        padding: EdgeInsets.zero,
        shadowColor: AppColors.blue.withValues(alpha: 0.1),
        notchMargin: notchMargin,
        shape: const CircularNotchedRectangle(),
        child: SizedBox(
          height: barHeight,
          child: Row(
            children: [
              // ── Home tab ─────────────────────────────────────
              Expanded(
                child: _buildTab(
                  icon: Icons.home_rounded,
                  label: AppConstants.home,
                  isSelected: selectedIndex.value == AppConstants.homeIndex,
                  onTap: onHomePressed,
                  u: u,
                  h: h,
                ),
              ),

              // ── Centre gap — exactly matches FAB + notch margins
              SizedBox(width: gapWidth),

              // ── Profile tab ───────────────────────────────────
              Expanded(
                child: _buildTab(
                  icon: Icons.person_rounded,
                  label: AppConstants.profile,
                  isSelected: selectedIndex.value == AppConstants.profileIndex,
                  onTap: onProfilePressed,
                  u: u,
                  h: h,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required double u,
    required double h,
  }) {
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.blue.withValues(alpha: 0.08),
      highlightColor: Colors.transparent,
      child: SizedBox.expand(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(
                horizontal: (u * 5).clamp(14.0, 22.0),
                vertical: (u * 1).clamp(3.0, 6.0),
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.blue.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular((u * 2.5).clamp(8.0, 12.0)),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.blue : AppColors.textMuted,
                size: (u * 6).clamp(20.0, 26.0),
              ),
            ),
            SizedBox(height: (h * 0.004).clamp(2.0, 5.0)),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.blue : AppColors.textMuted,
                fontSize: (u * 2.8).clamp(10.0, 13.0),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

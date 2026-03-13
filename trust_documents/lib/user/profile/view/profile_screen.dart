import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:trust_documents/user/profile/controller/profile_controller.dart';
import 'package:trust_documents/utils/theme.dart';

/// Profile screen — premium professional light theme, fully responsive
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final ProfileController controller = Get.put(ProfileController());
  late TextEditingController nameController;
  bool isEditMode = false;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(
      text: controller.userModel.value?.name ?? '',
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    nameController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;
    final double u = w / 100;

    return Container(
      color: AppColors.bg,
      child: Obx(() {
        if (controller.isLoading.value && controller.userModel.value == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.blue),
          );
        }
        final user = controller.userModel.value;
        if (user == null) {
          return _buildErrorState(u);
        }

        return FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Hero cover card
              _buildHero(user, u, h),
                    
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(u * 4, u * 4, u * 4, u * 4),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // ── Account details
                          _buildSectionTitle('Account Details', u),
                          SizedBox(height: u * 2),
                          _buildInfoRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: user.email,
                            u: u,
                          ),
                          _buildDivider(),
                          _buildInfoRow(
                            icon: Icons.verified_user_outlined,
                            label: 'Role',
                            value: _capitalize(user.role ?? 'User'),
                            u: u,
                          ),
                          _buildDivider(),
                          _buildInfoRow(
                            icon: Icons.calendar_month_outlined,
                            label: 'Member since',
                            value: DateFormat(
                              'MMMM d, yyyy',
                            ).format(user.createdAt),
                            u: u,
                          ),
                          SizedBox(height: u * 5),
                  
                          // ── Edit name section (visible only in edit mode)
                          if (isEditMode) ...[
                            _buildSectionTitle('Edit Name', u),
                            SizedBox(height: u * 2),
                            _buildNameField(u),
                            SizedBox(height: u * 3),
                            _buildSaveCancelRow(u),
                          ] else ...[
                            // ── Primary action button
                            _buildPrimaryButton(
                              icon: Icons.edit_rounded,
                              label: 'Edit Profile',
                              color: AppColors.blue,
                              onTap: () => setState(() {
                                isEditMode = true;
                                nameController.text =
                                    controller.userModel.value?.name ?? '';
                              }),
                              u: u,
                            ),
                            SizedBox(height: u * 2.5),
                            _buildDangerButton(u),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // ── Hero Cover ──────────────────────────────────────────────
  Widget _buildHero(dynamic user, double u, double h) {
    final String initials = _getInitials(user.name ?? '');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.blue,
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle background pattern circles
          Positioned(
            top: -u * 10,
            right: -u * 8,
            child: Container(
              width: u * 34,
              height: u * 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            bottom: -u * 6,
            left: -u * 10,
            child: Container(
              width: u * 29,
              height: u * 29,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Content
          Padding(
            padding: EdgeInsets.fromLTRB(u * 4, u * 6, u * 4, u * 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Avatar
                _buildAvatar(user, initials, u),
                SizedBox(height: u * 3),

                // Name (or edit field in edit mode)
                if (isEditMode)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: u * 4),
                    child: TextField(
                      controller: nameController,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: (u * 4.2).clamp(14.0, 19.0),
                        fontWeight: FontWeight.w700,
                      ),
                      cursorColor: Colors.white,
                      decoration: InputDecoration(
                        hintText: 'Your name',
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.15),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: u * 3,
                          vertical: u * 2,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(u * 2.5),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(u * 2.5),
                          borderSide: BorderSide(
                            color: Colors.white.withValues(alpha: 0.6),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Text(
                    user.name ?? 'User',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: (u * 4.8).clamp(17.0, 22.0),
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),

                SizedBox(height: u * 1.2),
                Text(
                  "✓ Secure Data • ☁ Cloud Backup • 🔒 Trusted Since 2026",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: (u * 0.1).clamp(10.0, 12.0),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: u * 3),

                // Role badge
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: u * 3,
                    vertical: u * 1.2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(u * 2.5),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: Colors.greenAccent,
                        size: (u * 3).clamp(10.0, 14.0),
                      ),
                      SizedBox(width: u * 1.2),
                      Text(
                        _capitalize('User Verified'),
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontSize: (u * 2.8).clamp(9.0, 12.0),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(dynamic user, String initials, double u) {
    final double size = (u * 20).clamp(72.0, 88.0);
    final double badgeSize = (u * 6.5).clamp(23.0, 29.0);

    return Obx(() {
      final bool uploading = controller.isUploadingPhoto.value;
      return GestureDetector(
        onTap: uploading ? null : () => controller.uploadProfilePhoto(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // ── Avatar circle
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: uploading
                  ? ClipOval(
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.35),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        ),
                      ),
                    )
                  : user.photoUrl != null
                  ? ClipOval(
                      child: Image.network(
                        user.photoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _buildInitialsAvatar(initials, size),
                      ),
                    )
                  : _buildInitialsAvatar(initials, size),
            ),

            // ── Camera badge (bottom-right)
            if (!uploading)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.blue, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    color: AppColors.blue,
                    size: badgeSize * 0.50,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildInitialsAvatar(String initials, double size) {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surface2,
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: AppColors.blue,
            fontSize: size * 0.34,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  // ── Section Title ──────────────────────────────────────────
  Widget _buildSectionTitle(String title, double u) {
    return SizedBox(
      width: double.infinity,
      child: Text(
        title.toUpperCase(),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: (u * 2.4).clamp(9.0, 11.0),
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // ── Info Row ────────────────────────────────────────────────
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required double u,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: u * 2.5),
      child: Row(
        children: [
          Container(
            width: (u * 7.5).clamp(27.0, 35.0),
            height: (u * 7.5).clamp(27.0, 35.0),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(u * 1.8),
            ),
            child: Icon(
              icon,
              color: AppColors.blue,
              size: (u * 3.8).clamp(13.0, 17.0),
            ),
          ),
          SizedBox(width: u * 3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: (u * 2.5).clamp(9.0, 11.0),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(height: u * 0.6),
                Text(
                  value,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: (u * 3.2).clamp(11.0, 14.0),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() =>
      Divider(color: AppColors.border, height: 1, thickness: 1);

  // ── Name field ─────────────────────────────────────────────
  Widget _buildNameField(double u) {
    return TextField(
      controller: nameController,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: (u * 3.3).clamp(12.0, 15.0),
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: 'Enter your name',
        hintStyle: TextStyle(color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.surface,
        prefixIcon: Icon(
          Icons.person_outline_rounded,
          color: AppColors.blue,
          size: 18,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: u * 3,
          vertical: u * 2.8,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(u * 2.5),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(u * 2.5),
          borderSide: BorderSide(color: AppColors.blue, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(u * 2.5),
          borderSide: BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  // ── Primary button ─────────────────────────────────────────
  Widget _buildPrimaryButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required double u,
  }) {
    return SizedBox(
      width: double.infinity,
      height: (u * 11).clamp(42.0, 50.0),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: (u * 4).clamp(14.0, 18.0)),
        label: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: (u * 3.3).clamp(12.0, 15.0),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 0,
          shadowColor: color.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(u * 2.5),
          ),
        ),
      ),
    );
  }

  // ── Save/Cancel row ────────────────────────────────────────
  Widget _buildSaveCancelRow(double u) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: (u * 11).clamp(42.0, 50.0),
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() => isEditMode = false);
                nameController.text = controller.userModel.value?.name ?? '';
              },
              icon: Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
                size: (u * 4).clamp(14.0, 18.0),
              ),
              label: Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: (u * 3.3).clamp(12.0, 15.0),
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.border, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(u * 2.5),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: u * 2.5),
        Expanded(
          child: SizedBox(
            height: (u * 11).clamp(42.0, 50.0),
            child: Obx(
              () => ElevatedButton.icon(
                onPressed: controller.isLoading.value
                    ? null
                    : () async {
                        final name = nameController.text.trim();
                        if (name.isEmpty) {
                          Get.snackbar(
                            'Error',
                            'Name cannot be empty',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppColors.red,
                            colorText: Colors.white,
                          );
                          return;
                        }
                        await controller.updateUserProfile(name: name);
                        setState(() => isEditMode = false);
                      },
                icon: controller.isLoading.value
                    ? SizedBox(
                        width: u * 3.8,
                        height: u * 3.8,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: (u * 4).clamp(14.0, 18.0),
                      ),
                label: Text(
                  controller.isLoading.value ? 'Saving…' : 'Save Changes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: (u * 3.2).clamp(11.0, 14.0),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  disabledBackgroundColor: AppColors.green.withValues(
                    alpha: 0.4,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(u * 2.5),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Danger (logout) button ─────────────────────────────────
  Widget _buildDangerButton(double u) {
    return SizedBox(
      width: double.infinity,
      height: (u * 11).clamp(42.0, 50.0),
      child: OutlinedButton.icon(
        onPressed: _showLogoutDialog,
        icon: Icon(
          Icons.logout_rounded,
          color: AppColors.red,
          size: (u * 4).clamp(14.0, 18.0),
        ),
        label: Text(
          'Logout',
          style: TextStyle(
            color: AppColors.red,
            fontSize: (u * 3.3).clamp(12.0, 15.0),
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: AppColors.red.withValues(alpha: 0.5),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(u * 2.5),
          ),
        ),
      ),
    );
  }

  // ── Logout Dialog ──────────────────────────────────────────
  void _showLogoutDialog() {
    final double w = MediaQuery.of(context).size.width;
    final double u = w / 100;

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(u * 4),
          side: BorderSide(color: AppColors.border),
        ),
        child: Padding(
          padding: EdgeInsets.all(u * 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: (u * 12).clamp(44.0, 56.0),
                height: (u * 12).clamp(44.0, 56.0),
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.red.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.logout_rounded,
                  color: AppColors.red,
                  size: (u * 5.5).clamp(20.0, 28.0),
                ),
              ),
              SizedBox(height: u * 3),
              Text(
                'Sign Out',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: (u * 4.2).clamp(15.0, 19.0),
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: u * 1.5),
              Text(
                'Are you sure you want to sign out?\nYou will need to log in again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: (u * 2.8).clamp(10.0, 12.0),
                  height: 1.55,
                ),
              ),
              SizedBox(height: u * 4.5),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.border, width: 1.5),
                        foregroundColor: AppColors.textSecondary,
                        padding: EdgeInsets.symmetric(vertical: u * 2.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(u * 2),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: (u * 3).clamp(11.0, 13.0),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: u * 2.5),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.logout();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: u * 2.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(u * 2),
                        ),
                      ),
                      child: Text(
                        'Sign Out',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: (u * 3).clamp(11.0, 13.0),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Error state ────────────────────────────────────────────
  Widget _buildErrorState(double u) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded, size: u * 12, color: AppColors.red),
          SizedBox(height: u * 3),
          Text(
            'Failed to load profile',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: (u * 3.3).clamp(12.0, 15.0),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────
  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

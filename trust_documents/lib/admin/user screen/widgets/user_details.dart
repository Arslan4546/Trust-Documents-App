import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trust_documents/admin/user%20screen/controller/user_controler.dart';
import 'package:trust_documents/admin/user%20screen/model/user_model.dart';
import 'package:trust_documents/utils/theme.dart';

class UserDetailsSheet extends StatelessWidget {
  final UserModel user;
  final UsersController controller;

  const UserDetailsSheet({
    super.key,
    required this.user,
    required this.controller,
  });

  Color _avatarColor(String name) {
    final palette = AppColors.avatarPalette;
    final idx = name.isNotEmpty ? name.codeUnitAt(0) % palette.length : 0;
    return palette[idx];
  }

  @override
  Widget build(BuildContext context) {
    final avatarColor = _avatarColor(user.name);
    final statusColor = user.isBlocked ? AppColors.red : AppColors.green;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Avatar
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: user.isBlocked
                  ? AppColors.red.withValues(alpha: 0.12)
                  : avatarColor.withValues(alpha: 0.12),
              border: Border.all(
                color: user.isBlocked
                    ? AppColors.red.withValues(alpha: 0.3)
                    : avatarColor.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: GoogleFonts.inter(
                  color: user.isBlocked ? AppColors.red : avatarColor,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Name
          Text(
            user.name,
            style: GoogleFonts.inter(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),

          // Email
          Text(
            user.email,
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),

          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  user.isBlocked
                      ? Icons.block_rounded
                      : Icons.check_circle_rounded,
                  size: 13,
                  color: statusColor,
                ),
                const SizedBox(width: 6),
                Text(
                  user.isBlocked ? 'BLOCKED' : 'ACTIVE',
                  style: GoogleFonts.inter(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Info table
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _detailRow(Icons.badge_outlined, 'User ID', user.id),
                Divider(height: 20, color: AppColors.border),
                _detailRow(
                  Icons.calendar_today_rounded,
                  'Joined',
                  '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
                ),
                if (user.role != null) ...[
                  Divider(height: 20, color: AppColors.border),
                  _detailRow(
                    Icons.admin_panel_settings_outlined,
                    'Role',
                    user.role!,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Get.back();
                    controller.toggleBlock(user);
                  },
                  icon: Icon(
                    user.isBlocked
                        ? Icons.lock_open_rounded
                        : Icons.block_rounded,
                    size: 17,
                  ),
                  label: Text(
                    user.isBlocked ? 'Unblock' : 'Block',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: user.isBlocked
                        ? AppColors.green
                        : AppColors.amber,
                    side: BorderSide(
                      color:
                          (user.isBlocked ? AppColors.green : AppColors.amber)
                              .withValues(alpha: 0.5),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.back();
                    controller.deleteUser(user);
                  },
                  icon: const Icon(Icons.delete_outline_rounded, size: 17),
                  label: Text(
                    'Delete',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.red,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.inter(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

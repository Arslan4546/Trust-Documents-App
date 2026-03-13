import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trust_documents/admin/user%20screen/controller/user_controler.dart';
import 'package:trust_documents/admin/user%20screen/model/user_model.dart';
import 'package:trust_documents/admin/user%20screen/widgets/user_details.dart';
import 'package:trust_documents/utils/theme.dart';

class UserCard extends StatelessWidget {
  final UserModel user;
  final UsersController controller;

  const UserCard({super.key, required this.user, required this.controller});

  Color _avatarColor(String name) {
    final palette = AppColors.avatarPalette;
    final idx = name.isNotEmpty ? name.codeUnitAt(0) % palette.length : 0;
    return palette[idx];
  }

  @override
  Widget build(BuildContext context) {
    final avatarColor = _avatarColor(user.name);
    final accentColor = user.isBlocked ? AppColors.red : AppColors.green;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showUserDetails(user),
        borderRadius: BorderRadius.circular(16),
        splashColor: AppColors.blue.withValues(alpha: 0.06),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: user.isBlocked
                  ? AppColors.red.withValues(alpha: 0.2)
                  : AppColors.border,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Left accent stripe ───────────────────────────────────
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                  ),
                ),

                // ── Card content ─────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        // Avatar
                        Stack(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: user.isBlocked
                                    ? AppColors.red.withValues(alpha: 0.15)
                                    : avatarColor.withValues(alpha: 0.15),
                              ),
                              child: user.photoUrl != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.network(
                                        user.photoUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            _avatarFallback(
                                              user.name,
                                              avatarColor,
                                            ),
                                      ),
                                    )
                                  : _avatarFallback(user.name, avatarColor),
                            ),
                            if (user.isBlocked)
                              Positioned(
                                bottom: -2,
                                right: -2,
                                child: Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: AppColors.red,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.surface,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.block_rounded,
                                    size: 9,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(width: 14),

                        // Name + email + status
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                user.name,
                                style: GoogleFonts.inter(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email,
                                style: GoogleFonts.inter(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accentColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: accentColor.withValues(
                                          alpha: 0.3,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          user.isBlocked
                                              ? Icons.block_rounded
                                              : Icons.check_circle_rounded,
                                          size: 10,
                                          color: accentColor,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          user.isBlocked ? 'Blocked' : 'Active',
                                          style: GoogleFonts.inter(
                                            color: accentColor,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (user.role != null) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.blue.withValues(
                                          alpha: 0.08,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        user.role!,
                                        style: GoogleFonts.inter(
                                          color: AppColors.blue,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Actions menu
                        PopupMenuButton<String>(
                          color: AppColors.surface,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: AppColors.border),
                          ),
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onSelected: (value) {
                            if (value == 'toggle') {
                              controller.toggleBlock(user);
                            }
                            if (value == 'delete') {
                              controller.deleteUser(user);
                            }
                            if (value == 'view') {
                              _showUserDetails(user);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'view',
                              child: _menuItem(
                                Icons.visibility_outlined,
                                'View Details',
                                AppColors.blue,
                              ),
                            ),
                            PopupMenuItem(
                              value: 'toggle',
                              child: _menuItem(
                                user.isBlocked
                                    ? Icons.lock_open_rounded
                                    : Icons.block_rounded,
                                user.isBlocked ? 'Unblock User' : 'Block User',
                                user.isBlocked
                                    ? AppColors.green
                                    : AppColors.amber,
                              ),
                            ),
                            const PopupMenuDivider(),
                            PopupMenuItem(
                              value: 'delete',
                              child: _menuItem(
                                Icons.delete_outline_rounded,
                                'Delete User',
                                AppColors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatarFallback(String name, Color color) {
    return Center(
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: GoogleFonts.inter(
          color: color,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _menuItem(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.inter(
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _showUserDetails(UserModel user) {
    Get.bottomSheet(
      UserDetailsSheet(user: user, controller: controller),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

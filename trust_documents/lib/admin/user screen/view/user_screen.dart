import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trust_documents/admin/user%20screen/controller/user_controler.dart';
import 'package:trust_documents/admin/user%20screen/widgets/stat_card.dart';
import 'package:trust_documents/admin/user%20screen/widgets/user_card.dart';
import 'package:trust_documents/utils/theme.dart';

class UsersManagementScreen extends StatelessWidget {
  UsersManagementScreen({super.key});

  final UsersController controller = Get.put(UsersController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F5FF),
      body: Column(
        children: [
          // ── Gradient Header ─────────────────────────────────────────────
          _GradientHeader(controller: controller),

          // ── Search + Filter bar ─────────────────────────────────────────
          _SearchFilterBar(controller: controller),

          // ── User List ───────────────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 36,
                        height: 36,
                        child: CircularProgressIndicator(
                          color: AppColors.blue,
                          strokeWidth: 2.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Loading users…',
                        style: GoogleFonts.inter(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (controller.filteredUsers.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.blue.withValues(alpha: 0.08),
                                AppColors.blue.withValues(alpha: 0.15),
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.people_outline_rounded,
                            size: 44,
                            color: AppColors.blue.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'No users found',
                          style: GoogleFonts.inter(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search or filter.',
                          style: GoogleFonts.inter(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
                itemCount: controller.filteredUsers.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final user = controller.filteredUsers[index];
                  return UserCard(user: user, controller: controller);
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ── Gradient Header ───────────────────────────────────────────────────────────
class _GradientHeader extends StatelessWidget {
  final UsersController controller;
  const _GradientHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A56DB), Color(0xFF2D8EFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User Management',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Obx(
                      () => Text(
                        '${controller.totalUsers} registered users',
                        style: GoogleFonts.inter(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Stats row
          Obx(
            () => Row(
              children: [
                UserStatPill(
                  label: 'Total',
                  count: controller.totalUsers,
                  color: Colors.white,
                  textColor: const Color(0xFF1A56DB),
                  icon: Icons.people_alt_rounded,
                ),
                const SizedBox(width: 8),
                UserStatPill(
                  label: 'Active',
                  count: controller.activeUsers,
                  color: Colors.white.withValues(alpha: 0.15),
                  textColor: Colors.white,
                  icon: Icons.check_circle_outline_rounded,
                ),
                const SizedBox(width: 8),
                UserStatPill(
                  label: 'Blocked',
                  count: controller.blockedUsers,
                  color: Colors.white.withValues(alpha: 0.15),
                  textColor: Colors.white,
                  icon: Icons.block_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Search + Filter Bar ───────────────────────────────────────────────────────
class _SearchFilterBar extends StatelessWidget {
  final UsersController controller;
  const _SearchFilterBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search bar
          Container(
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.onSearch,
              style: GoogleFonts.inter(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Search by name or email…',
                hintStyle: GoogleFonts.inter(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                suffixIcon: Obx(
                  () => controller.searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: AppColors.textMuted,
                            size: 18,
                          ),
                          onPressed: () {
                            controller.searchController.clear();
                            controller.onSearch('');
                          },
                        )
                      : const SizedBox.shrink(),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Filter pills
          Obx(
            () => Row(
              children: [
                _FilterPill(
                  label: 'All',
                  icon: Icons.grid_view_rounded,
                  value: 'all',
                  current: controller.filterStatus.value,
                  onTap: controller.setFilter,
                  activeColor: AppColors.blue,
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Active',
                  icon: Icons.check_circle_outline_rounded,
                  value: 'active',
                  current: controller.filterStatus.value,
                  onTap: controller.setFilter,
                  activeColor: AppColors.green,
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Blocked',
                  icon: Icons.block_rounded,
                  value: 'blocked',
                  current: controller.filterStatus.value,
                  onTap: controller.setFilter,
                  activeColor: AppColors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final String value;
  final String current;
  final IconData icon;
  final Color activeColor;
  final Function(String) onTap;

  const _FilterPill({
    required this.label,
    required this.value,
    required this.current,
    required this.icon,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = current == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? activeColor : activeColor.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? activeColor : activeColor.withValues(alpha: 0.25),
            width: 1.3,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: selected ? Colors.white : activeColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                color: selected ? Colors.white : activeColor,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

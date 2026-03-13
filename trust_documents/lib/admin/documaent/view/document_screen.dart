import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trust_documents/admin/documaent/viewModel/document_controller.dart';
import 'package:trust_documents/admin/documaent/widgets/document_card.dart';
import 'package:trust_documents/admin/documaent/widgets/filter_chip_row.dart';
import 'package:trust_documents/utils/theme.dart';

class DocumentListScreen extends StatelessWidget {
  const DocumentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(DocumentController());

    return Scaffold(
      backgroundColor: const Color(0xFFF0F5FF),
      body: Column(
        children: [
          // ── Gradient Header ───────────────────────────────────────────────
          _GradientHeader(ctrl: ctrl),

          // ── Filter Row ────────────────────────────────────────────────────
          const FilterChipRow(),

          // ── Document List ─────────────────────────────────────────────────
          Expanded(
            child: Obx(() {
              if (ctrl.isLoading.value) {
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
                        'Loading documents…',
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

              final docs = ctrl.filteredDocuments;

              if (docs.isEmpty) {
                return _EmptyState(filter: ctrl.selectedFilter.value);
              }

              return RefreshIndicator(
                onRefresh: ctrl.fetchDocuments,
                color: AppColors.blue,
                backgroundColor: AppColors.surface,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                  itemCount: docs.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, i) => DocumentCard(doc: docs[i]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ── Gradient Header Widget ────────────────────────────────────────────────────
class _GradientHeader extends StatelessWidget {
  final DocumentController ctrl;
  const _GradientHeader({required this.ctrl});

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
          // Back button + title row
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
                      'Documents Review',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Obx(
                      () => Text(
                        '${ctrl.totalCount} total documents',
                        style: GoogleFonts.inter(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // ── Stats Row ────────────────────────────────────────────────────
          Obx(
            () => Row(
              children: [
                _StatPill(
                  label: 'Total',
                  icon: Icons.file_copy_sharp,
                  count: ctrl.totalCount,
                  color: Colors.white,
                  textColor: const Color(0xFF1A56DB),
                ),
                const SizedBox(width: 8),
                _StatPill(
                  label: 'Pending',
                  count: ctrl.pendingCount,
                  color: Colors.white.withValues(alpha: 0.15),
                  textColor: Colors.white,
                  icon: Icons.hourglass_empty_rounded,
                ),
                const SizedBox(width: 8),
                _StatPill(
                  label: 'Approved',
                  count: ctrl.approvedCount,
                  color: Colors.white.withValues(alpha: 0.15),
                  textColor: Colors.white,
                  icon: Icons.check_circle_outline_rounded,
                ),
                const SizedBox(width: 8),
                _StatPill(
                  label: 'Rejected',
                  count: ctrl.rejectedCount,
                  color: Colors.white.withValues(alpha: 0.15),
                  textColor: Colors.white,
                  icon: Icons.cancel_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color textColor;
  final IconData? icon;

  const _StatPill({
    required this.label,
    required this.count,
    required this.color,
    required this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            if (icon != null)
              Icon(icon, size: 14, color: textColor.withValues(alpha: 0.8)),
            if (icon != null) const SizedBox(height: 3),
            Text(
              count.toString(),
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: textColor.withValues(alpha: 0.8),
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty State Widget ────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String filter;
  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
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
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open_rounded,
                size: 44,
                color: AppColors.blue.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              filter == 'All' ? 'No Documents Yet' : 'No $filter Documents',
              style: GoogleFonts.inter(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              filter == 'All'
                  ? 'Documents submitted by users will appear here.'
                  : 'There are no documents with "$filter" status.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

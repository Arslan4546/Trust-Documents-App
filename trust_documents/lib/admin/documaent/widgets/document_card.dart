import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trust_documents/admin/documaent/model/ducument_model.dart';
import 'package:trust_documents/admin/documaent/viewModel/document_controller.dart';
import 'package:trust_documents/admin/documaent/widgets/document_detail_screen.dart';
import 'package:trust_documents/admin/documaent/widgets/file_type_icon.dart';
import 'package:trust_documents/admin/documaent/widgets/status_badge.dart';
import 'package:trust_documents/utils/theme.dart';

class DocumentCard extends StatelessWidget {
  final DocumentModel doc;
  const DocumentCard({super.key, required this.doc});

  Color _accentColor(DocStatus status) {
    switch (status) {
      case DocStatus.approved:
        return AppColors.green;
      case DocStatus.rejected:
        return AppColors.red;
      default:
        return AppColors.amber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<DocumentController>();

    return Obx(() {
      final current = ctrl.filteredDocuments.firstWhere(
        (d) => d.id == doc.id,
        orElse: () => doc,
      );

      final accent = _accentColor(current.status);

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.to(() => DocumentDetailScreen(docId: doc.id)),
          borderRadius: BorderRadius.circular(11),
          splashColor: AppColors.blue.withValues(alpha: 0.06),
          highlightColor: AppColors.blue.withValues(alpha: 0.03),
          child: Ink(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Left accent stripe ─────────────────────────────
                  Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(11),
                        bottomLeft: Radius.circular(11),
                      ),
                    ),
                  ),

                  // ── Card content ───────────────────────────────────
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FileTypeIcon(fileType: current.fileType),
                              const SizedBox(width: 9),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      current.title,
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        color: AppColors.textPrimary,
                                        letterSpacing: 0.1,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          width: 15,
                                          height: 15,
                                          decoration: BoxDecoration(
                                            color: AppColors.blue.withValues(
                                              alpha: 0.12,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              current.uploader.isNotEmpty
                                                  ? current.uploader[0]
                                                        .toUpperCase()
                                                  : '?',
                                              style: GoogleFonts.inter(
                                                fontSize: 7,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.blue,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            current.uploader,
                                            style: GoogleFonts.inter(
                                              color: AppColors.textSecondary,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.schedule_rounded,
                                          size: 9,
                                          color: AppColors.textMuted,
                                        ),
                                        const SizedBox(width: 3),
                                        Expanded(
                                          child: Text(
                                            current.uploadedAt.toString(),
                                            style: GoogleFonts.inter(
                                              color: AppColors.textMuted,
                                              fontSize: 9,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 6),
                              StatusBadge(status: current.status),
                            ],
                          ),

                          // ── Footer ─────────────────────────────────
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'Tap to review',
                                  style: GoogleFonts.inter(
                                    fontSize: 9,
                                    color: AppColors.blue.withValues(
                                      alpha: 0.7,
                                    ),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 11,
                                  color: AppColors.blue.withValues(alpha: 0.7),
                                ),
                              ],
                            ),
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
    });
  }
}

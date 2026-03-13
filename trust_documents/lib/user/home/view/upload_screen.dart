import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trust_documents/user/home/viewModel/controller/dashboard_controller.dart';
import 'package:trust_documents/user/home/constants/app_constants.dart';
import 'package:trust_documents/utils/theme.dart';

/// Upload screen — pick → preview → submit
class UploadScreen extends StatelessWidget {
  final UserDashboardController controller =
      Get.find<UserDashboardController>();

  UploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final double h = MediaQuery.of(context).size.height;
    final double u = w / 100;

    return Container(
      color: AppColors.bg,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(u * 4, h * 0.015, u * 4, h * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPageHeader(u),
            SizedBox(height: u * 4),

            // ── Step 1: Drop zone (hidden after file picked) ──
            Obx(
              () => controller.selectedFileName.value.isEmpty
                  ? _buildDropZone(u, h)
                  : _buildFilePreview(u),
            ),

            SizedBox(height: u * 4),

            // ── Format cards (hidden after file picked) ───────
            Obx(
              () => controller.selectedFileName.value.isEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionLabel('Supported Formats', u),
                        SizedBox(height: u * 2),
                        _buildFormatCards(u),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),

            SizedBox(height: u * 4),
            _buildSecurityNotice(u),
            SizedBox(height: u * 2),
          ],
        ),
      ),
    );
  }

  // ── Page Header ─────────────────────────────────────────────
  Widget _buildPageHeader(double u) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Document',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: (u * 5).clamp(16.0, 22.0),
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: u * 1),
        Text(
          'Choose a PDF or image file to securely store in the cloud.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: (u * 2.8).clamp(10.0, 13.0),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ── Step 1 : Drop Zone ──────────────────────────────────────
  Widget _buildDropZone(double u, double h) {
    return Obx(() {
      final isLoading = controller.isLoading.value;

      return GestureDetector(
        onTap: isLoading ? null : () => controller.pickDocument(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: h * 0.038),
          decoration: BoxDecoration(
            color: isLoading
                ? AppColors.blue.withValues(alpha: 0.04)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(u * 3),
            border: Border.all(
              color: isLoading
                  ? AppColors.blue.withValues(alpha: 0.5)
                  : AppColors.border,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.blue.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: (u * 14).clamp(48.0, 64.0),
                height: (u * 14).clamp(48.0, 64.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.blue.withValues(alpha: 0.1),
                  border: Border.all(
                    color: AppColors.blue.withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.cloud_upload_outlined,
                  size: (u * 6).clamp(22.0, 32.0),
                  color: AppColors.blue,
                ),
              ),
              SizedBox(height: u * 2.5),
              Text(
                'Tap to choose a file',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: (u * 3.5).clamp(12.0, 15.0),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: u * 1),
              Text(
                'PDF · JPG · PNG',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: (u * 2.8).clamp(10.0, 12.0),
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: u * 3.5),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: u * 5.5,
                  vertical: u * 2.2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.blue,
                  borderRadius: BorderRadius.circular(u * 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.blue.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: (u * 3.5).clamp(13.0, 18.0),
                    ),
                    SizedBox(width: u * 1.5),
                    Text(
                      'Choose File',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: (u * 3.2).clamp(11.0, 14.0),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ── Step 2 : File Preview + Submit ──────────────────────────
  Widget _buildFilePreview(double u) {
    return Obx(() {
      final name = controller.selectedFileName.value;
      final sizeLabel = controller.selectedFileSize.value;
      final isUploading = controller.isLoading.value;
      final ext = name.split('.').last.toLowerCase();

      final IconData fileIcon = _iconForExt(ext);
      final Color fileColor = _colorForExt(ext);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── File card ──────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(u * 3),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(u * 3),
              border: Border.all(color: AppColors.border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: fileColor.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                // File type icon
                Container(
                  width: (u * 11).clamp(38.0, 52.0),
                  height: (u * 11).clamp(38.0, 52.0),
                  decoration: BoxDecoration(
                    color: fileColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(u * 2.5),
                    border: Border.all(
                      color: fileColor.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    fileIcon,
                    color: fileColor,
                    size: (u * 5.5).clamp(18.0, 26.0),
                  ),
                ),
                SizedBox(width: u * 3),
                // File info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Custom document name (primary)
                      if (controller.customDocumentName.value.isNotEmpty) ...[
                        Text(
                          controller.customDocumentName.value,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: (u * 3.2).clamp(11.0, 14.0),
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: u * 0.4),
                        Text(
                          name,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: (u * 2.4).clamp(9.0, 11.0),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ] else
                        Text(
                          name,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: (u * 3.2).clamp(11.0, 14.0),
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      SizedBox(height: u * 0.8),
                      Row(
                        children: [
                          _buildChip(ext.toUpperCase(), fileColor, u),
                          if (sizeLabel.isNotEmpty) ...[
                            SizedBox(width: u * 1.5),
                            Text(
                              sizeLabel,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: (u * 2.5).clamp(9.0, 11.0),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                // Remove / change file
                GestureDetector(
                  onTap: isUploading
                      ? null
                      : () => controller.clearSelectedFile(),
                  child: Container(
                    padding: EdgeInsets.all(u * 1.5),
                    decoration: BoxDecoration(
                      color: AppColors.red.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors.red,
                      size: (u * 3.5).clamp(13.0, 17.0),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: u * 3),

          // ── Upload progress ────────────────────────────────
          if (isUploading) ...[
            Obx(() {
              final progress = controller.uploadProgress.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Uploading…',
                        style: TextStyle(
                          color: AppColors.blue,
                          fontSize: (u * 2.8).clamp(10.0, 12.0),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: TextStyle(
                          color: AppColors.blue,
                          fontSize: (u * 2.8).clamp(10.0, 12.0),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: u * 1.5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(u * 1),
                    child: LinearProgressIndicator(
                      value: progress > 0 ? progress : null,
                      minHeight: u * 1.2,
                      backgroundColor: AppColors.blue.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.blue),
                    ),
                  ),
                  SizedBox(height: u * 3),
                ],
              );
            }),
          ],

          // ── Action buttons ─────────────────────────────────
          Row(
            children: [
              // Change file
              Expanded(
                child: SizedBox(
                  height: (u * 10).clamp(40.0, 48.0),
                  child: OutlinedButton.icon(
                    onPressed: isUploading
                        ? null
                        : () => controller.pickDocument(),
                    icon: Icon(
                      Icons.swap_horiz_rounded,
                      size: (u * 3.5).clamp(13.0, 17.0),
                    ),
                    label: Text(
                      'Change',
                      style: TextStyle(
                        fontSize: (u * 3).clamp(11.0, 13.0),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: BorderSide(color: AppColors.border, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(u * 2.5),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: u * 2.5),
              // Submit
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: (u * 10).clamp(40.0, 48.0),
                  child: ElevatedButton.icon(
                    onPressed: isUploading
                        ? null
                        : () => controller.submitDocument(),
                    icon: isUploading
                        ? SizedBox(
                            width: u * 3.5,
                            height: u * 3.5,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.cloud_upload_rounded,
                            color: Colors.white,
                            size: (u * 3.5).clamp(13.0, 17.0),
                          ),
                    label: Text(
                      isUploading ? 'Uploading…' : 'Submit',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: (u * 3).clamp(11.0, 13.0),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      disabledBackgroundColor: AppColors.blue.withValues(
                        alpha: 0.45,
                      ),
                      elevation: 0,
                      shadowColor: AppColors.blue.withValues(alpha: 0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(u * 2.5),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  // ── Section Label ───────────────────────────────────────────
  Widget _buildSectionLabel(String label, double u) {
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

  // ── Format Cards ────────────────────────────────────────────
  Widget _buildFormatCards(double u) {
    return Row(
      children: [
        Expanded(
          child: _buildFormatCard(
            icon: Icons.picture_as_pdf_rounded,
            iconColor: AppColors.red,
            title: 'PDF',
            subtitle: 'Portable Document\nFormat',
            u: u,
          ),
        ),
        SizedBox(width: u * 2.5),
        Expanded(
          child: _buildFormatCard(
            icon: Icons.image_rounded,
            iconColor: AppColors.blue,
            title: 'Images',
            subtitle: 'JPG, PNG\nformats',
            u: u,
          ),
        ),
      ],
    );
  }

  Widget _buildFormatCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required double u,
  }) {
    return Container(
      padding: EdgeInsets.all(u * 3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(u * 2.5),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: iconColor.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: (u * 8).clamp(28.0, 36.0),
            height: (u * 8).clamp(28.0, 36.0),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(u * 1.8),
              border: Border.all(
                color: iconColor.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: (u * 4).clamp(14.0, 19.0),
            ),
          ),
          SizedBox(height: u * 2),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: (u * 3.2).clamp(11.0, 14.0),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: u * 0.8),
          Text(
            subtitle,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: (u * 2.5).clamp(9.0, 12.0),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ── Security Notice ─────────────────────────────────────────
  Widget _buildSecurityNotice(double u) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(u * 3),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(u * 2.5),
        border: Border.all(
          color: AppColors.amber.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.shield_rounded,
            color: AppColors.amber,
            size: (u * 3.5).clamp(13.0, 17.0),
          ),
          SizedBox(width: u * 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Secure Upload',
                  style: TextStyle(
                    color: AppColors.amber,
                    fontSize: (u * 2.8).clamp(10.0, 12.0),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: u * 0.8),
                Text(
                  AppConstants.securityTip,
                  style: TextStyle(
                    color: AppColors.amber.withValues(alpha: 0.8),
                    fontSize: (u * 2.5).clamp(9.0, 11.0),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────
  Widget _buildChip(String label, Color color, double u) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: u * 2, vertical: u * 0.6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(u * 1.2),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: (u * 2.2).clamp(8.0, 10.0),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  IconData _iconForExt(String ext) {
    switch (ext) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color _colorForExt(String ext) {
    switch (ext) {
      case 'pdf':
        return AppColors.red;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return AppColors.blue;
      default:
        return AppColors.textSecondary;
    }
  }
}

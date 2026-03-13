import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trust_documents/admin/documaent/model/ducument_model.dart';
import 'package:trust_documents/admin/documaent/viewModel/document_controller.dart';
import 'package:trust_documents/admin/documaent/widgets/action_button.dart';
import 'package:trust_documents/admin/documaent/widgets/file_type_icon.dart';
import 'package:trust_documents/admin/documaent/widgets/image_screen.dart';
import 'package:trust_documents/admin/documaent/widgets/pdf_screen_viewer.dart';
import 'package:trust_documents/admin/documaent/widgets/status_badge.dart';

class DocumentDetailScreen extends StatelessWidget {
  final String docId;

  const DocumentDetailScreen({super.key, required this.docId});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(DocumentController());

    return Obx(() {
      final allDocs = ctrl.filteredDocuments;
      DocumentModel? doc;
      try {
        doc = allDocs.firstWhere((d) => d.id == docId);
      } catch (_) {
        doc = null;
      }

      if (doc == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Details')),
          body: const Center(child: Text('Document not found.')),
        );
      }

      return Scaffold(
        backgroundColor: const Color(0xFFF0F4F8),
        appBar: AppBar(
          iconTheme: IconThemeData(
            color: Colors.white, 
          ),
          backgroundColor: const Color(0xFF0073E6),
          foregroundColor: Colors.white,
          elevation: 0,
          toolbarHeight: 42,
          title: const Text(
            'Document Details',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PreviewCard(doc: doc!),
              const SizedBox(height: 8),
              _InfoCard(doc: doc),
              const SizedBox(height: 8),
              _ActionsSection(doc: doc, ctrl: ctrl),
            ],
          ),
        ),
      );
    });
  }
}

// ─── Preview Card ──────────────────────────────────────────────────────────────

class _PreviewCard extends StatelessWidget {
  final DocumentModel doc;
  const _PreviewCard({required this.doc});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (doc.fileType.toLowerCase() == "pdf") {
          log(doc.file);
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => PdfScreen(doc: doc)));
        } else if (doc.fileType.toLowerCase() == "image") {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => ImageScreen(doc: doc)),
          );
        }
      },
      child: Container(
        width: double.infinity,
        height: 90,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            FileTypeIcon(fileType: doc.fileType, size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap to open • ${doc.fileSize}',
                    style: TextStyle(color: Colors.grey[400], fontSize: 10),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

// ─── Info Card ────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final DocumentModel doc;
  const _InfoCard({required this.doc});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Document Info',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
          ),
          const SizedBox(height: 6),
          _InfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Uploader',
            value: doc.uploader,
          ),
          _InfoRow(
            icon: Icons.insert_drive_file_outlined,
            label: 'File Type',
            value: doc.fileType,
          ),
          _InfoRow(
            icon: Icons.calendar_today_rounded,
            label: 'Uploaded',
            value: doc.uploadedAt.toString(),
          ),
          _InfoRow(
            icon: Icons.storage_rounded,
            label: 'File Size',
            value: doc.fileSize,
          ),
          _InfoRow(
            icon: Icons.info_outline_rounded,
            label: 'Status',
            valueWidget: StatusBadge(status: doc.status),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Widget? valueWidget;

  const _InfoRow({
    required this.icon,
    required this.label,
    this.value,
    this.valueWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 13, color: Colors.grey[400]),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
          const Spacer(),
          valueWidget ??
              Text(
                value ?? '',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
        ],
      ),
    );
  }
}

// ─── Actions Section ──────────────────────────────────────────────────────────

class _ActionsSection extends StatelessWidget {
  final DocumentModel doc;
  final DocumentController ctrl;

  const _ActionsSection({required this.doc, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    if (doc.status == DocStatus.pending) {
      return Column(
        children: [
          ActionButton(
            label: 'Approve Document',
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF2E7D32),
            onTap: () async {
              await ctrl.approve(doc);
              Get.back();
            },
            filled: true,
          ),
          const SizedBox(height: 6),
          ActionButton(
            label: 'Reject Document',
            icon: Icons.cancel_rounded,
            color: const Color(0xFFC62828),
            onTap: () async {
              await ctrl.reject(doc);
              Get.back();
            },
          ),
        ],
      );
    }

    return ActionButton(
      label: doc.status.name,
      icon: doc.status == DocStatus.approved ? Icons.done : Icons.cancel,
      color: const Color(0xFF37474F),
      onTap: () {},
    );
  }
}

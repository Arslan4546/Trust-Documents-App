// lib/app/models/document_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

enum DocStatus { pending, approved, rejected }

class DocumentModel {
  final String id;
  final String userId; // ID of the user who uploaded
  final String title;
  final String file;
  final String uploader;
  final String fileType; // PDF, DOCX, XLSX, IMG
  final DateTime uploadedAt;
  final String fileSize;
  DocStatus status;

  DocumentModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.uploader,
    required this.fileType,
    required this.uploadedAt,
    required this.fileSize,
    this.status = DocStatus.pending,
    required this.file,
  });

  /// Factory to create DocumentModel from Firestore
  factory DocumentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Convert status string to enum
    DocStatus parseStatus(String? status) {
      switch (status) {
        case 'approved':
          return DocStatus.approved;
        case 'rejected':
          return DocStatus.rejected;
        default:
          return DocStatus.pending;
      }
    }

    return DocumentModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      uploader: data['uploader'] ?? '',
      fileType: data['fileType'] ?? '',
      uploadedAt:(data['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fileSize: data['fileSize'] ?? '',
      file: data['file'] ?? '',
      status: parseStatus(data['status'] as String?),
    );
  }

  /// Returns a copy with updated status
  DocumentModel copyWith({DocStatus? status}) => DocumentModel(
        id: id,
        userId: userId,
        title: title,
        uploader: uploader,
        fileType: fileType,
        uploadedAt: uploadedAt,
        fileSize: fileSize,
        file: file,
        status: status ?? this.status,
      );

  /// Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'uploader': uploader,
      'fileType': fileType,
      'uploadedAt': uploadedAt,
      'fileSize': fileSize,
      'file': file,
      'status': status.name,
    };
  }
}
import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trust_documents/admin/documaent/model/ducument_model.dart';

class DocumentController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── State ──────────────────────────────────────────────────────────────────
  final RxList<DocumentModel> _allDocuments = <DocumentModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString selectedFilter = 'All'.obs;

  StreamSubscription? _docsSub;

  // ── Getters ────────────────────────────────────────────────────────────────
  List<DocumentModel> get filteredDocuments {
    switch (selectedFilter.value) {
      case 'Pending':
        return _allDocuments.where((d) => d.status == DocStatus.pending).toList();
      case 'Approved':
        return _allDocuments.where((d) => d.status == DocStatus.approved).toList();
      case 'Rejected':
        return _allDocuments.where((d) => d.status == DocStatus.rejected).toList();
      default:
        return _allDocuments.toList();
    }
  }

  int get totalCount    => _allDocuments.length;
  int get pendingCount  => _allDocuments.where((d) => d.status == DocStatus.pending).length;
  int get approvedCount => _allDocuments.where((d) => d.status == DocStatus.approved).length;
  int get rejectedCount => _allDocuments.where((d) => d.status == DocStatus.rejected).length;

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    fetchDocuments();
  }

  @override
  void onClose() {
    _docsSub?.cancel();
    super.onClose();
  }

  // ── Actions ────────────────────────────────────────────────────────────────
  Future<void> fetchDocuments() async {
    isLoading.value = true;
    await _docsSub?.cancel(); // cancel previous subscription before re-subscribing

    _docsSub = _firestore.collection('document').snapshots().listen(
      (snapshot) {
        _allDocuments.value =
            snapshot.docs.map((doc) => DocumentModel.fromFirestore(doc)).toList();
        isLoading.value = false;
      },
      onError: (e) {
        isLoading.value = false;
        log('fetchDocuments error: $e');
        _showSnack(
          title: 'Error',
          message: 'Failed to load documents: $e',
          color: Colors.red.shade900,
        );
      },
    );
  }

  void setFilter(String filter) => selectedFilter.value = filter;

  Future<void> approve(DocumentModel doc) async {
    await _updateStatus(doc, DocStatus.approved);
    _showSnack(
      title: 'Approved ✅',
      message: '"${doc.title}" has been approved.',
      color: const Color(0xFF2E7D32),
    );
  }

  Future<void> reject(DocumentModel doc) async {
    await _updateStatus(doc, DocStatus.rejected);
    _showSnack(
      title: 'Rejected ❌',
      message: '"${doc.title}" has been rejected.',
      color: const Color(0xFFC62828),
    );
  }

  Future<void> resetToPending(DocumentModel doc) async {
    await _updateStatus(doc, DocStatus.pending);
    _showSnack(
      title: 'Reset 🔄',
      message: '"${doc.title}" moved back to pending.',
      color: const Color(0xFF37474F),
    );
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  /// Optimistically updates local state, then persists to Firestore.
  /// Rolls back the local change if the Firestore write fails.
  Future<void> _updateStatus(DocumentModel doc, DocStatus newStatus) async {
    final index = _allDocuments.indexWhere((d) => d.id == doc.id);

    // 1. Optimistic local update so UI responds instantly
    if (index != -1) {
      _allDocuments[index] = doc.copyWith(status: newStatus);
      _allDocuments.refresh();
    }

    // 2. Persist to Firestore
    try {
      await _firestore.collection('document').doc(doc.id).update({
        'status': newStatus.name, // e.g. "approved" / "rejected" / "pending"
        'updatedAt': FieldValue.serverTimestamp(),
      });
      log('Status updated → ${doc.id} : ${newStatus.name}');
    } catch (e) {
      log('_updateStatus error: $e');

      // 3. Roll back local state on failure
      if (index != -1) {
        _allDocuments[index] = doc; // restore original doc
        _allDocuments.refresh();
      }

      _showSnack(
        title: 'Update Failed',
        message: 'Could not update "${doc.title}". Please try again.',
        color: Colors.red.shade900,
      );
    }
  }

  void _showSnack({
    required String title,
    required String message,
    required Color color,
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: color,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      icon: const SizedBox.shrink(),
    );
  }
}
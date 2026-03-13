import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxInt totalUsers      = 0.obs;
  final RxInt totalDocuments  = 0.obs;
  final RxInt approvedCount   = 0.obs;
  final RxInt rejectedCount   = 0.obs;
  final RxInt pendingCount    = 0.obs;
  final RxBool isLoading      = true.obs;

  StreamSubscription? _docsSub;
  StreamSubscription? _usersSub;

  @override
  void onInit() {
    super.onInit();
    _listenToDocuments();
    _listenToUsers();
  }

  @override
  void onClose() {
    _docsSub?.cancel();
    _usersSub?.cancel();
    super.onClose();
  }

  void _listenToDocuments() {
    _docsSub = _firestore.collection('document').snapshots().listen(
      (snapshot) {
        final docs = snapshot.docs;
        totalDocuments.value = docs.length;
        approvedCount.value  = docs.where((d) => d['status'] == 'approved').length;
        rejectedCount.value  = docs.where((d) => d['status'] == 'rejected').length;
        pendingCount.value   = docs.where((d) => d['status'] == 'pending').length;
        isLoading.value = false;
      },
      onError: (e) {
        isLoading.value = false;
        Get.snackbar(
          'Error', 'Failed to load documents: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade900,
          colorText: Colors.white,
        );
      },
    );
  }

  void _listenToUsers() {
    _usersSub = _firestore.collection('users').snapshots().listen(
      (snapshot) => totalUsers.value = snapshot.docs.length,
      onError: (e) => Get.snackbar(
        'Error', 'Failed to load users: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
      ),
    );
  }
}
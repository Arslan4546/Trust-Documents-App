import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_rx/src/rx_workers/rx_workers.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:trust_documents/admin/user%20screen/model/user_model.dart';
import 'package:trust_documents/admin/user%20screen/widgets/confirm_dialog.dart';

class UsersController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxList<UserModel> users = <UserModel>[].obs;
  final RxList<UserModel> filteredUsers = <UserModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString searchQuery = ''.obs;
  final RxString filterStatus = 'all'.obs; // 'all' | 'active' | 'blocked'

  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
    // React to search/filter changes
    ever(searchQuery, (_) => applyFilter());
    ever(filterStatus, (_) => applyFilter());
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void fetchUsers() {
    isLoading.value = true;
    _firestore.collection('users').snapshots().listen(
      (snapshot) {
        users.value =
            snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
        applyFilter();
        isLoading.value = false;
      },
      onError: (e) {
        isLoading.value = false;
        Get.snackbar(
          'Error',
          'Failed to load users: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade900,
          colorText: Colors.white,
        );
      },
    );
  }

  void applyFilter() {
    List<UserModel> result = List.from(users);

    // Filter by status
    if (filterStatus.value == 'active') {
      result = result.where((u) => !u.isBlocked).toList();
    } else if (filterStatus.value == 'blocked') {
      result = result.where((u) => u.isBlocked).toList();
    }

    // Filter by search query
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      result = result
          .where((u) =>
              u.name.toLowerCase().contains(q) ||
              u.email.toLowerCase().contains(q))
          .toList();
    }

    filteredUsers.value = result;
  }

  Future<void> toggleBlock(UserModel user) async {
    final newStatus = !user.isBlocked;
    final action = newStatus ? 'Block' : 'Unblock';

    // Confirm dialog
    final confirmed = await Get.dialog<bool>(
      ConfirmDialog(
        title: '$action User',
        message: newStatus
            ? 'Are you sure you want to block "${user.name}"? They will lose access to the app.'
            : 'Are you sure you want to unblock "${user.name}"? They will regain access.',
        confirmText: action,
        isDestructive: newStatus,
      ),
    );

    if (confirmed != true) return;

    try {
      await _firestore.collection('users').doc(user.id).update({
        'isBlocked': newStatus,
        'blockedAt': newStatus ? FieldValue.serverTimestamp() : null,
      });

      Get.snackbar(
        '✓ Success',
        '${user.name} has been ${newStatus ? 'blocked' : 'unblocked'}.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor:
            newStatus ? Colors.orange.shade900 : Colors.green.shade900,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update user: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
      );
    }
  }

  Future<void> deleteUser(UserModel user) async {
    final confirmed = await Get.dialog<bool>(
      ConfirmDialog(
        title: 'Delete User',
        message:
            'Permanently delete "${user.name}"? This action cannot be undone.',
        confirmText: 'Delete',
        isDestructive: true,
      ),
    );

    if (confirmed != true) return;

    try {
      await _firestore.collection('users').doc(user.id).delete();
      Get.snackbar(
        '✓ Deleted',
        '${user.name} has been removed.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete user: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
      );
    }
  }

  void setFilter(String status) => filterStatus.value = status;

  void onSearch(String query) => searchQuery.value = query;

  int get totalUsers => users.length;
  int get activeUsers => users.where((u) => !u.isBlocked).length;
  int get blockedUsers => users.where((u) => u.isBlocked).length;
}

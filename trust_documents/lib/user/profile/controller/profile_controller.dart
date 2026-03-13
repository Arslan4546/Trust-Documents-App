import 'dart:io';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'package:trust_documents/admin/user%20screen/model/user_model.dart';
import 'package:trust_documents/auth/login/view/login_screen.dart';

// ─────────────────────────────────────────────────────────────
//  🔑  Replace with your actual Cloudinary credentials
// ─────────────────────────────────────────────────────────────
const String _cloudName = 'dckbgl1gl'; // e.g. 'dxyz123abc'
const String _uploadPreset = 'trust_docs'; // unsigned preset name
// ─────────────────────────────────────────────────────────────

class ProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _picker = ImagePicker();

  final RxBool isLoading = false.obs;
  final RxBool isUploadingPhoto = false.obs;
  final Rx<UserModel?> userModel = Rx<UserModel?>(null);
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
  }

  // ── Fetch user data from Firestore ────────────────────────
  Future<void> fetchUserData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final user = _auth.currentUser;
      if (user == null) {
        errorMessage.value = 'User not authenticated';
        return;
      }

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        userModel.value = UserModel.fromFirestore(doc);
      } else {
        errorMessage.value = 'User data not found';
      }
    } catch (e) {
      errorMessage.value = 'Error fetching user data: $e';
      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ── Update display name (± optional photoUrl) ─────────────
  Future<void> updateUserProfile({
    required String name,
    String? photoUrl,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _firestore.collection('users').doc(user.uid).update({
        'name': name,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Keep Firebase Auth display name in sync
      await user.updateDisplayName(name);

      userModel.value =
          userModel.value?.copyWith(name: name, photoUrl: photoUrl) ??
          UserModel(
            id: user.uid,
            name: name,
            email: user.email ?? '',
            photoUrl: photoUrl,
            isBlocked: false,
            role: 'user',
            createdAt: DateTime.now(),
          );

      Get.snackbar(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      errorMessage.value = 'Error updating profile: $e';
      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ─────────────────────────────────────────────────────────
  //  📸  Pick from gallery → Cloudinary → Firestore
  // ─────────────────────────────────────────────────────────
  Future<void> uploadProfilePhoto() async {
    // 1️⃣  Open gallery
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85, // compress before upload
      maxWidth: 800,
    );
    if (picked == null) return; // user cancelled

    isUploadingPhoto.value = true;
    errorMessage.value = '';

    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // 2️⃣  Upload file to Cloudinary
      final String? cloudinaryUrl = await _uploadToCloudinary(
        File(picked.path),
      );

      if (cloudinaryUrl == null) {
        throw Exception('Cloudinary upload returned no URL');
      }

      // 3️⃣  Save URL to Firestore
      await _firestore.collection('users').doc(user.uid).update({
        'photoUrl': cloudinaryUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 4️⃣  Update reactive local model → UI re-renders instantly
      userModel.value = userModel.value?.copyWith(photoUrl: cloudinaryUrl);

      Get.snackbar(
        'Success',
        'Profile photo updated',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      errorMessage.value = 'Error uploading photo: $e';
      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  // ─────────────────────────────────────────────────────────
  //  ☁️  Cloudinary unsigned upload
  // ─────────────────────────────────────────────────────────
  Future<String?> _uploadToCloudinary(File imageFile) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..fields['folder'] = 'profile_photos'
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return data['secure_url'] as String?;
    }

    // Log failure details for debugging
    print(
      '[Cloudinary] upload failed '
      '${response.statusCode}: ${response.body}',
    );
    return null;
  }

  // ── Helpers ────────────────────────────────────────────────
  String get currentUserEmail => _auth.currentUser?.email ?? '';
  String get currentUserId => _auth.currentUser?.uid ?? '';

  // ── Logout ─────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _auth.signOut();

      userModel.value = null;
      errorMessage.value = '';

      Get.offAll(() => LoginScreen());

      Get.snackbar(
        'Success',
        'Logged out successfully',
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      errorMessage.value = 'Error logging out: $e';
      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}

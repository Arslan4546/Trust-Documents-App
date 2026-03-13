import 'dart:io';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // ← fixes content-type on multipart

import 'package:trust_documents/user/home/service/firestore_service.dart';
import 'package:trust_documents/admin/documaent/model/ducument_model.dart';
import 'package:trust_documents/admin/documaent/widgets/image_screen.dart';
import 'package:trust_documents/admin/documaent/widgets/pdf_screen_viewer.dart';

// ─────────────────────────────────────────────────────────────
//  🔑  Cloudinary credentials
// ─────────────────────────────────────────────────────────────
const String _cloudName = 'dckbgl1gl';
const String _uploadPreset = 'trust_docs';
// ─────────────────────────────────────────────────────────────

class UserDashboardController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxList<DocumentSnapshot> documents = RxList<DocumentSnapshot>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxDouble uploadProgress = 0.0.obs;

  // ── Two-step upload state ──────────────────────────────────
  final RxString selectedFileName = ''.obs;
  final RxString selectedFileSize = ''.obs;
  final RxString customDocumentName = ''.obs;

  String? _pickedFilePath;
  String? _pickedFileExtension;

  @override
  void onInit() {
    super.onInit();
    _loadDocuments();
  }

  void _loadDocuments() {
    _firestoreService.getUserDocuments().listen((docs) {
      documents.value = docs;
    });
  }

  // ─────────────────────────────────────────────────────────
  //  📂  Step 1 — Pick file only
  // ─────────────────────────────────────────────────────────
  Future<void> pickDocument() async {
    try {
      errorMessage.value = '';

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
        withData: false, // use path — avoids memory issues on large files
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;

      // Guard: path must exist on mobile
      if (file.path == null) {
        Get.snackbar(
          'Error',
          'Could not read file path. Try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      _pickedFilePath = file.path;
      _pickedFileExtension = file.extension?.toLowerCase() ?? 'jpg';

      selectedFileName.value = file.name;
      selectedFileSize.value = formatFileSize(file.size);
      uploadProgress.value = 0.0;

      // Ask user for a custom document name
      final nameWithoutExt = file.name.contains('.')
          ? file.name.substring(0, file.name.lastIndexOf('.'))
          : file.name;
      final enteredName = await _showNameInputDialog(nameWithoutExt);
      if (enteredName != null && enteredName.trim().isNotEmpty) {
        customDocumentName.value = enteredName.trim();
      } else {
        // User cancelled — clear the selection
        clearSelectedFile();
        return;
      }
    } catch (e) {
      errorMessage.value = 'Error picking file: $e';
      Get.snackbar(
        'Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // ─────────────────────────────────────────────────────────
  //  🚀  Step 2 — Upload to Cloudinary → save to Firestore
  // ─────────────────────────────────────────────────────────
  Future<void> submitDocument() async {
    if (_pickedFilePath == null) {
      Get.snackbar(
        'No file',
        'Please pick a file first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final user = _auth.currentUser;
    if (user == null) {
      Get.snackbar(
        'Error',
        'User not authenticated.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      uploadProgress.value = 0.0;

      final ext = _pickedFileExtension ?? 'jpg';
      final fileType = ext == 'pdf' ? 'pdf' : 'image';

      // 1️⃣  Upload to Cloudinary
      final String? cloudinaryUrl = await _uploadToCloudinary(
        filePath: _pickedFilePath!,
        ext: ext,
        fileType: fileType,
      );

      if (cloudinaryUrl == null) {
        // Error was already shown inside _uploadToCloudinary
        return;
      }

      // 2️⃣  Save to Firestore
      final saveName = customDocumentName.value.isNotEmpty
          ? '${customDocumentName.value}.$ext'
          : selectedFileName.value;
      await _firestore.collection('document').add({
        'title': saveName,
        'fileType': fileType,
        'fileSize': selectedFileSize.value,
        'uploadedAt': FieldValue.serverTimestamp(),
        'userId': user.uid,
        'uploader': user.email,
        'status': 'pending',
        'file': cloudinaryUrl,
      });

      clearSelectedFile();

      Get.snackbar(
        'Uploaded',
        'Document submitted successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF16A34A),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
      );
    } catch (e) {
      errorMessage.value = 'Upload error: $e';
      debugPrint('[submitDocument] $e');
      Get.snackbar(
        'Upload Failed',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isLoading.value = false;
      uploadProgress.value = 0.0;
    }
  }

  // ─────────────────────────────────────────────────────────
  //  ☁️  Cloudinary upload  (fixed)
  //
  //  Key fixes vs previous version:
  //  1. Explicit MediaType on the multipart file (required by Cloudinary)
  //  2. PDFs → /raw/upload,  images → /image/upload
  //  3. Full error body shown in snackbar so you can see exactly what failed
  //  4. Guards against empty/null file path
  // ─────────────────────────────────────────────────────────
  Future<String?> _uploadToCloudinary({
    required String filePath,
    required String ext,
    required String fileType,
  }) async {
    try {
      final file = File(filePath);

      // Verify file exists before trying to upload
      if (!await file.exists()) {
        Get.snackbar(
          'Error',
          'File not found on device.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return null;
      }

      // Cloudinary resource type:
      //   "raw"   → PDFs and other non-image files
      //   "image" → jpg, png, etc.
      final resourceType = fileType == 'pdf' ? 'raw' : 'image';

      // Correct MIME type for the multipart field — Cloudinary rejects
      // uploads without this on some presets
      final mimeType = _mimeType(ext);

      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudName/$resourceType/upload',
      );

      uploadProgress.value = 0.1;

      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..fields['folder'] = 'documents'
        ..files.add(
          await http.MultipartFile.fromPath(
            'file',
            filePath,
            contentType: MediaType.parse(mimeType), // ← critical fix
          ),
        );

      uploadProgress.value = 0.3;

      final streamedResponse = await request.send();
      uploadProgress.value = 0.8;

      final response = await http.Response.fromStream(streamedResponse);
      uploadProgress.value = 1.0;

      debugPrint('[Cloudinary] status: ${response.statusCode}');
      debugPrint('[Cloudinary] body:   ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final url = data['secure_url'] as String?;
        debugPrint('[Cloudinary] ✅ secure_url: $url');
        return url;
      }

      // ── Show the real Cloudinary error so you know what went wrong ──
      String cloudinaryError = 'Unknown error';
      try {
        final errData = json.decode(response.body) as Map<String, dynamic>;
        cloudinaryError =
            (errData['error'] as Map?)?['message'] ?? response.body;
      } catch (_) {
        cloudinaryError = response.body;
      }

      debugPrint('[Cloudinary] ❌ $cloudinaryError');
      Get.snackbar(
        'Cloudinary Error (${response.statusCode})',
        cloudinaryError,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        duration: const Duration(seconds: 6), // long so you can read it
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return null;
    } catch (e) {
      debugPrint('[Cloudinary] exception: $e');
      Get.snackbar(
        'Network Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return null;
    }
  }

  // ── MIME type helper ───────────────────────────────────────
  String _mimeType(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'application/octet-stream';
    }
  }

  // ── Clear state ────────────────────────────────────────────
  void clearSelectedFile() {
    _pickedFilePath = null;
    _pickedFileExtension = null;
    selectedFileName.value = '';
    selectedFileSize.value = '';
    customDocumentName.value = '';
    uploadProgress.value = 0.0;
  }

  // ── Name input dialog ─────────────────────────────────────
  Future<String?> _showNameInputDialog(String defaultName) async {
    final textController = TextEditingController(text: defaultName);
    return await Get.dialog<String>(
      Dialog(
        backgroundColor: const Color(0xFFFFFFFF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFD0E0FF)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF2D8EFF).withValues(alpha: 0.1),
                  border: Border.all(
                    color: const Color(0xFF2D8EFF).withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.edit_document,
                  color: Color(0xFF2D8EFF),
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Name Your Document',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enter a name to save this\ndocument with',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF4B6A9B),
                  fontSize: 13,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: textController,
                autofocus: true,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  hintText: 'Document name',
                  hintStyle: const TextStyle(
                    color: Color(0xFFAFC4E0),
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF4F7FF),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD0E0FF)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFD0E0FF)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF2D8EFF),
                      width: 1.5,
                    ),
                  ),
                  prefixIcon: const Icon(
                    Icons.description_outlined,
                    color: Color(0xFF4B6A9B),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back<String>(result: null),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFFD0E0FF),
                          width: 1.5,
                        ),
                        foregroundColor: const Color(0xFF4B6A9B),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final name = textController.text.trim();
                        Get.back<String>(
                          result: name.isEmpty ? defaultName : name,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2D8EFF),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Save Name',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // ─────────────────────────────────────────────────────────
  //  Legacy single-step flow — kept as-is
  // ─────────────────────────────────────────────────────────
  Future<void> pickAndUploadDocument() async {
    try {
      errorMessage.value = '';

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      if (file.path == null) return;

      final ext = file.extension?.toLowerCase() ?? '';
      final fileType = ext == 'pdf' ? 'pdf' : 'image';

      final bool? confirmed = await Get.dialog<bool>(
        _buildConfirmDialog(
          fileName: file.name,
          fileType: fileType,
          fileIcon: fileType == 'pdf' ? '📄' : '🖼️',
          fileSize: formatFileSize(file.size),
        ),
        barrierDismissible: false,
      );

      if (confirmed != true) return;

      isLoading.value = true;

      final String? cloudinaryUrl = await _uploadToCloudinary(
        filePath: file.path!,
        ext: ext,
        fileType: fileType,
      );

      if (cloudinaryUrl == null) return; // error already shown

      final user = _auth.currentUser;
      await _firestore
          .collection('users')
          .doc(user?.uid)
          .collection('documents')
          .add({
            'fileName': file.name,
            'url': cloudinaryUrl,
            'fileType': fileType,
            'extension': ext,
            'fileSize': formatFileSize(file.size),
            'uploadedAt': FieldValue.serverTimestamp(),
            'uploadedBy': user?.uid,
          });

      Get.snackbar(
        'Uploaded',
        'Document submitted successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF16A34A),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
      );
    } catch (e) {
      errorMessage.value = 'Error: $e';
      Get.snackbar(
        'Upload Failed',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isLoading.value = false;
      uploadProgress.value = 0.0;
    }
  }

  Widget _buildConfirmDialog({
    required String fileName,
    required String fileType,
    required String fileIcon,
    required String fileSize,
  }) {
    return Dialog(
      backgroundColor: const Color(0xFFFFFFFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFD0E0FF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFF2D8EFF).withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF2D8EFF).withValues(alpha: 0.25),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.cloud_upload_rounded,
                color: Color(0xFF2D8EFF),
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Submit Document?',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Are you sure you want to submit\nthis document for review?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF4B6A9B),
                fontSize: 13,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD0E0FF)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(fileIcon, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fileName,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '$fileType · $fileSize',
                          style: const TextStyle(
                            color: Color(0xFF4B6A9B),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(result: false),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Color(0xFFD0E0FF),
                        width: 1.5,
                      ),
                      foregroundColor: const Color(0xFF4B6A9B),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Get.back(result: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D8EFF),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Submit',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Delete document ────────────────────────────────────────
  Future<void> deleteDocument(String docId, String filePath) async {
    try {
      isLoading.value = true;
      await _firestoreService.deleteDocument(
        documentId: docId,
        filePath: filePath,
      );
      Get.snackbar(
        'Success',
        'Document deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Error deleting document: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ── Helpers ────────────────────────────────────────────────
  String formatFileSize(dynamic size) {
    if (size == null) return 'Unknown';
    final int bytes = size as int;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  String getFileIcon(String fileType) => fileType == 'pdf' ? '📄' : '🖼️';

  void openDocument({
    required String fileType,
    required String fileName,
    required String filePath,
    required String fileSize,
  }) {
    final documentModel = DocumentModel(
      id: '',
      userId: '',
      title: fileName,
      uploader: 'Me',
      fileType: fileType,
      uploadedAt: DateTime.now(),
      fileSize: fileSize,
      file: filePath,
    );

    if (fileType.toLowerCase() == 'pdf') {
      Get.to(() => PdfScreen(doc: documentModel));
    } else {
      Get.to(() => ImageScreen(doc: documentModel));
    }
  }
}

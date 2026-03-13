import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  // Upload document to Firebase Storage and save metadata to Firestore
  Future<String?> uploadDocument({
    required String fileName,
    required String filePath,
    required String fileType, // 'pdf' or 'image'
  }) async {
    try {
      final user = currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Calculate file size
      final file = File(filePath);
      final fileSize = await file.length();
      String formattedSize = _formatFileSize(fileSize);

      // Save metadata to Firestore using DocumentModel structure
      final docRef = await _firestore.collection('document').add({
        'userId': user.uid,
        'title': fileName,
        'uploader': user.displayName ?? 'Anonymous',
        'fileType': fileType,
        'uploadedAt': FieldValue.serverTimestamp(),
        'fileSize': formattedSize,
        'file': filePath,
        'status': 'pending',
      });

      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  // Get user's documents from Firestore
  Stream<List<DocumentSnapshot>> getUserDocuments() {
    final user = currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('document')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs;
          // Sort by uploadedAt timestamp client-side (descending)
          docs.sort((a, b) {
            final aTime = a['uploadedAt'] as Timestamp?;
            final bTime = b['uploadedAt'] as Timestamp?;
            if (aTime == null || bTime == null) return 0;
            return bTime.compareTo(aTime);
          });
          return docs;
        });
  }

  // Delete document from Firestore
  Future<void> deleteDocument({
    required String documentId,
    required String filePath,
  }) async {
    try {
      final user = currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Delete from local file system if needed
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }

      // Delete from Firestore
      await _firestore.collection('document').doc(documentId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Format file size from bytes
  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}

import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  Rx<User?> firebaseUser = Rx<User?>(null);
  RxString role = ''.obs;
  // Fetch role from Firestore
  Future<void> fetchRole(String uid) async {
    try {
      log(uid);
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        role.value = doc.data()?['role'];
      } else {
        role.value = 'user';
      }
    } catch (e) {
      role.value = 'user';
      log('Error fetching role: $e');
    }
  }

  bool get isAdmin => role.value == 'admin';
  bool get isLoggedIn => firebaseUser.value != null;

  /// Email/Password Sign In
  Future<String?> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      firebaseUser.value = _auth.currentUser;
      await fetchRole(firebaseUser.value!.uid);
      return null; // success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Authentication failed';
    } catch (e) {
      log('Unknown error: $e');
      return 'Unknown error occurred';
    }
  }

  Future<void> initialize() async {
    await _googleSignIn.initialize(
      clientId:
          "86286255875-6191kv88q8c2cb1epc0vo1jfk3186f9k.apps.googleusercontent.com",
      serverClientId:
          "86286255875-6191kv88q8c2cb1epc0vo1jfk3186f9k.apps.googleusercontent.com",
    );
  }

  /// Google Sign In
  Future<String?> signInWithGoogle() async {
    try {
      await initialize();
      final GoogleSignInAccount? googleUser = await GoogleSignIn.instance
          .authenticate();
      if (googleUser == null) return 'Google sign-in aborted';

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      firebaseUser.value = userCredential.user;

      // Optional: save user to Firestore if new
      final userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.value!.uid)
          .get();
      if (!userDoc.exists) {
        await _firestore.collection('users').doc(firebaseUser.value!.uid).set({
          "role": "user",
          "name": firebaseUser.value!.displayName ?? "User",
          "email": firebaseUser.value!.email,
          "photoUrl": firebaseUser.value!.photoURL ?? "",
          "isBlocked": false,
          "createdAt": FieldValue.serverTimestamp(),
        });
      }

      await fetchRole(firebaseUser.value!.uid);

      return null; // success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Google sign-in failed';
    } catch (e) {
      log('Google sign-in unknown error: $e');
      return 'Unknown error occurred';
    }
  }

  /// Email/Password Sign Up
  Future<String?> signUpWithEmail(
    String email,
    String password,
    String name,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      firebaseUser.value = userCredential.user;

      await _firestore.collection("users").doc(firebaseUser.value!.uid).set({
        "role": "user",
        "name": name,
        "email": email,
        "photoUrl":
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRhtMRbtowke9ZnnGtyYJmIuJaB2Q1y5I-3IA&s",
        "isBlocked": false,
        "createdAt": FieldValue.serverTimestamp(),
      });

      await fetchRole(firebaseUser.value!.uid);

      return null; // success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign up failed';
    } catch (e) {
      log('Unknown sign-up error: $e');
      return 'Unknown error occurred';
    }
  }

  /// Check current logged-in user
  User? checkAccess() {
    final user = _auth.currentUser;
    log(user?.toString() ?? "No user logged in");
    return user;
  }

  /// Sign out — clears Firebase + Google session and navigates to login
  Future<void> signOut() async {
    try {
      // Sign out from Google if the user signed in with Google
      try {
        await _googleSignIn.signOut();
      } catch (_) {
        // Google not initialized or user signed in via email — ignore
      }
      await _auth.signOut();
      firebaseUser.value = null;
      role.value = '';
      // Remove all routes and go to login
      Get.offAllNamed('/login');
    } catch (e) {
      log('Error during sign out: $e');
      Get.snackbar(
        'Error',
        'Failed to sign out. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

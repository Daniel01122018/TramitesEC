import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late final GoogleSignIn? _googleSignIn;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthService() {
    if (kIsWeb || (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS)) {
      _googleSignIn = GoogleSignIn();
    } else {
      _googleSignIn = null;
    }
  }

  // Admin email whitelist (add your Google account here)
  final List<String> _adminEmails = [
    'danielcabrera1998yt@gmail.com',
  ];

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      if (_googleSignIn == null) {
        throw 'Google Sign-In no está soportado en esta plataforma.';
      }

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn!.signIn();
      
      if (googleUser == null) {
        // User canceled the sign-in
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);

      // Create user document if it doesn't exist
      await _createUserDocument(userCredential.user!);

      return userCredential;
    } catch (e) {
      print('Error signing in with Google: $e');
      rethrow;
    }
  }

  /// Sign in with Email/Password (for Windows/Admin)
  Future<UserCredential?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Create user document if it doesn't exist
      await _createUserDocument(userCredential.user!);
      
      return userCredential;
    } catch (e) {
      print('Error signing in with Email: $e');
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    final futures = <Future>[_auth.signOut()];
    if (_googleSignIn != null) {
      futures.add(_googleSignIn!.signOut());
    }
    await Future.wait(futures);
  }

  /// Check if current user is admin
  Future<bool> isAdmin(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data()?['isAdmin'] ?? false;
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }

  /// Check if an email is in the admin whitelist
  bool isAdminEmail(String email) {
    return _adminEmails.contains(email.toLowerCase());
  }

  /// Create or update user document
  Future<void> _createUserDocument(User user) async {
    final userRef = _firestore.collection('users').doc(user.uid);
    final doc = await userRef.get();

    final isAdmin = isAdminEmail(user.email ?? '');

    if (!doc.exists) {
      // Create new user document
      await userRef.set({
        'email': user.email,
        'displayName': user.displayName,
        'photoURL': user.photoURL,
        'isAdmin': isAdmin,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      // Update existing user
      await userRef.update({
        'displayName': user.displayName,
        'photoURL': user.photoURL,
        'isAdmin': isAdmin, // Always update admin status based on whitelist
        'lastLogin': FieldValue.serverTimestamp(),
      });
    }
  }
}

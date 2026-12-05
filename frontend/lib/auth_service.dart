import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';

import 'models/skillora_models.dart';

/// Authentication service that handles Firebase Auth operations
/// and integrates with the Skillora local state.
class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  /// Current user from Firebase
  User? get currentUser => _auth.currentUser;

  /// Whether user is signed in (both Firebase and local)
  bool get isSignedIn => currentUser != null;

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e));
    } on PlatformException catch (e) {
      throw Exception(e.message ?? 'Authentication failed');
    }
  }

  /// Sign up with email and password
  Future<void> signUpWithEmail(
    String email,
    String password,
    UserProfile profile,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user profile to Firestore
      await saveUserProfile(userCredential.user!.uid, profile);
    } on FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e));
    } on PlatformException catch (e) {
      throw Exception(e.message ?? 'Registration failed');
    }
  }

  /// Save user profile to Firestore
  Future<void> saveUserProfile(String uid, UserProfile profile) async {
    await _firestore.collection('users').doc(uid).set({
      'fullName': profile.fullName,
      'degree': profile.degree,
      'graduationYear': profile.graduationYear,
      'experienceLevel': profile.experienceLevel,
      'customSkills': profile.customSkills,
      'signedIn': profile.signedIn,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Sign out from Firebase
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out');
    }
  }

  /// Load user profile from Firestore
  Future<UserProfile> loadUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        return UserProfile(
          fullName: data['fullName'] ?? '',
          degree: data['degree'] ?? '',
          graduationYear: data['graduationYear'] ?? '',
          experienceLevel: data['experienceLevel'] ?? 'Student / Intern',
          customSkills: List<String>.from(data['customSkills'] ?? []),
          signedIn: data['signedIn'] ?? false,
        );
      }
    } catch (e) {
      // Ignore errors
    }
    return const UserProfile(
      fullName: '',
      degree: '',
      graduationYear: '',
      experienceLevel: 'Student / Intern',
      customSkills: [],
      signedIn: false,
    );
  }

  /// Upload resume file to Firebase Storage and save URL
  Future<void> uploadResume(
    String uid,
    RoleId roleId,
    Uint8List fileBytes,
    String fileName,
  ) async {
    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('resumes')
          .child(uid)
          .child('${roleId.idString}_$fileName');

      await storageRef.putData(fileBytes);
      final downloadUrl = await storageRef.getDownloadURL();

      // Save the resume URL to Firestore
      await _saveUserResumeUrl(uid, roleId, downloadUrl);
    } on FirebaseException catch (e) {
      throw Exception('Upload failed: ${e.message}');
    } on PlatformException catch (e) {
      throw Exception(e.message ?? 'Upload failed');
    }
  }

  /// Save resume URL to Firestore under user document
  Future<void> _saveUserResumeUrl(
    String uid,
    RoleId roleId,
    String downloadUrl,
  ) async {
    final doc = await _firestore.collection('users').doc(uid).get();

    final existing = doc.data();
    final currentResumes =
        (existing?['resumeUrls'] as Map<String, dynamic>?) ?? {};

    currentResumes[roleId.idString] = downloadUrl;

    await _firestore.collection('users').doc(uid).update({
      'resumeUrls': currentResumes,
    });
  }

  /// Get download URL for a user's resume
  Future<String?> getResumeUrl(String uid, RoleId roleId) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        return data['resumeUrls']?[roleId.idString] as String?;
      }
    } catch (e) {
      // Ignore errors
    }
    return null;
  }

  /// Check if user has a resume uploaded
  Future<bool> hasResume(String uid, RoleId roleId) async {
    final url = await getResumeUrl(uid, roleId);
    return url != null && url.isNotEmpty;
  }

  /// Get error message from FirebaseAuthException
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'The email address is already in use';
      case 'weak-password':
        return 'The password is too weak';
      case 'invalid-email':
        return 'The email address is not valid';
      case 'user-disabled':
        return 'This user has been disabled';
      default:
        return e.message ?? 'Authentication failed';
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/encryption_service.dart';
import '../storage/storage_helper.dart';

/// Handles all Firebase operations: authentication, cloud backup,
/// and cloud restore for account-mode users.
class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── Authentication ─────────────────────────────────────────

  /// Creates a new user with Firebase Auth and stores encrypted
  /// password + profile in Firestore.
  static Future<String?> signUp(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid == null) return 'unknown_error';

      // Store encrypted password + profile in Firestore
      await _firestore.collection('users').doc(uid).set({
        'email': email.trim(),
        'encryptedPassword': EncryptionService.encrypt(password),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return null; // success
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } catch (e) {
      if (kDebugMode) print('Firebase signUp error: $e');
      return 'unknown_error';
    }
  }

  /// Signs in with Firebase Auth.
  static Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null; // success
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } catch (e) {
      if (kDebugMode) print('Firebase signIn error: $e');
      return 'invalid_credentials';
    }
  }

  /// Signs out of Firebase Auth.
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Returns the currently authenticated Firebase user.
  static User? get currentUser => _auth.currentUser;

  /// Whether a user is currently signed into Firebase.
  static bool get isSignedIn => _auth.currentUser != null;

  // ─── Cloud Backup ───────────────────────────────────────────

  /// Backs up all local data (students + payments) to Firestore
  /// under the current user's document.
  static Future<bool> backupToCloud() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return false;

      final data = StorageHelper.exportAllData();

      await _firestore.collection('backups').doc(uid).set({
        'data': data,
        'backedUpAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      if (kDebugMode) print('Backup error: $e');
      return false;
    }
  }

  /// Restores data from Firestore cloud backup into local Hive storage.
  static Future<bool> restoreFromCloud() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return false;

      final doc = await _firestore.collection('backups').doc(uid).get();
      if (!doc.exists || doc.data() == null) return false;

      final backupData = doc.data()!;
      if (backupData['data'] == null) return false;

      final data = Map<String, dynamic>.from(backupData['data']);
      await StorageHelper.importAllData(data);

      return true;
    } catch (e) {
      if (kDebugMode) print('Restore error: $e');
      return false;
    }
  }

  /// Gets the last backup timestamp for the current user.
  static Future<DateTime?> getLastBackupTime() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return null;

      final doc = await _firestore.collection('backups').doc(uid).get();
      if (!doc.exists || doc.data() == null) return null;

      final timestamp = doc.data()!['backedUpAt'] as Timestamp?;
      return timestamp?.toDate();
    } catch (e) {
      return null;
    }
  }

  // ─── Error Mapping ──────────────────────────────────────────

  static String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'email_exists';
      case 'invalid-email':
        return 'invalid_email';
      case 'weak-password':
        return 'password_too_short';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'invalid_credentials';
      case 'too-many-requests':
        return 'too_many_requests';
      case 'network-request-failed':
        return 'network_error';
      default:
        return 'unknown_error';
    }
  }
}

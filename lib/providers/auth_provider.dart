import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/firebase_service.dart';
import '../storage/storage_helper.dart';

class AuthProvider with ChangeNotifier {
  static const String _authKey = 'auth_status';
  static const String _guestKey = 'is_guest';
  static const String _userKey = 'current_user';

  bool _isLoggedIn = false;
  bool _isGuest = false;
  bool _isBusy = false;
  AppUser? _currentUser;

  bool get isLoggedIn => _isLoggedIn;
  bool get isGuest => _isGuest;
  bool get isBusy => _isBusy;
  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _isLoggedIn || _isGuest;

  AuthProvider() {
    _loadAuthState();
  }

  void _loadAuthState() {
    _isLoggedIn = StorageHelper.getBool(_authKey) ?? false;
    _isGuest = StorageHelper.getBool(_guestKey) ?? false;

    if (_isLoggedIn) {
      final userData = StorageHelper.getMap(_userKey);
      if (userData != null) {
        _currentUser = AppUser.fromJson(userData);
      }
      // Also check if Firebase is signed in
      if (!FirebaseService.isSignedIn) {
        // Firebase session expired but local is still logged in.
        // We keep local state. Firebase re-auth handled at next
        // backup/restore attempt.
      }
    }
    notifyListeners();
  }

  /// Sign up via Firebase Auth + store encrypted password in Firestore.
  Future<String?> signUp(String email, String password) async {
    _isBusy = true;
    notifyListeners();

    try {
      final error = await FirebaseService.signUp(email, password);
      if (error != null) {
        _isBusy = false;
        notifyListeners();
        return error;
      }

      final user = AppUser(email: email.trim(), password: '');
      await StorageHelper.saveMap(_userKey, user.toJson());
      await StorageHelper.setBool(_authKey, true);
      await StorageHelper.setBool(_guestKey, false);

      _currentUser = user;
      _isLoggedIn = true;
      _isGuest = false;
    } catch (e) {
      if (kDebugMode) print('AuthProvider signUp error: $e');
      _isBusy = false;
      notifyListeners();
      return 'unknown_error';
    }

    _isBusy = false;
    notifyListeners();
    return null;
  }

  /// Sign in via Firebase Auth.
  Future<String?> signIn(String email, String password) async {
    _isBusy = true;
    notifyListeners();

    try {
      final error = await FirebaseService.signIn(email, password);
      if (error != null) {
        _isBusy = false;
        notifyListeners();
        return error;
      }

      final user = AppUser(email: email.trim(), password: '');
      await StorageHelper.saveMap(_userKey, user.toJson());
      await StorageHelper.setBool(_authKey, true);
      await StorageHelper.setBool(_guestKey, false);

      _currentUser = user;
      _isLoggedIn = true;
      _isGuest = false;
    } catch (e) {
      if (kDebugMode) print('AuthProvider signIn error: $e');
      _isBusy = false;
      notifyListeners();
      return 'unknown_error';
    }

    _isBusy = false;
    notifyListeners();
    return null;
  }

  Future<void> continueAsGuest() async {
    await StorageHelper.setBool(_guestKey, true);
    await StorageHelper.setBool(_authKey, false);

    _isGuest = true;
    _isLoggedIn = false;
    _currentUser = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    await FirebaseService.signOut();
    await StorageHelper.setBool(_authKey, false);
    await StorageHelper.setBool(_guestKey, false);
    await StorageHelper.remove(_userKey);

    _isLoggedIn = false;
    _isGuest = false;
    _currentUser = null;
    notifyListeners();
  }

  /// Cloud backup — only for account users.
  Future<bool> backupToCloud() async {
    if (_isGuest || !_isLoggedIn) return false;

    _isBusy = true;
    notifyListeners();

    final success = await FirebaseService.backupToCloud();

    _isBusy = false;
    notifyListeners();
    return success;
  }

  /// Cloud restore — only for account users.
  Future<bool> restoreFromCloud() async {
    if (_isGuest || !_isLoggedIn) return false;

    _isBusy = true;
    notifyListeners();

    final success = await FirebaseService.restoreFromCloud();

    _isBusy = false;
    notifyListeners();
    return success;
  }

  /// Gets the last backup timestamp.
  Future<DateTime?> getLastBackupTime() async {
    if (_isGuest || !_isLoggedIn) return null;
    return FirebaseService.getLastBackupTime();
  }

}

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../storage/storage_helper.dart';
import 'firebase_service.dart';

enum BackupFrequency { off, daily, weekly, monthly }

class BackupService {
  static const String _frequencyKey = 'backup_frequency';
  static const String _lastAutoBackupKey = 'last_auto_backup';
  static const String _wifiOnlyKey = 'backup_wifi_only';

  static Timer? _autoBackupTimer;

  static BackupFrequency getFrequency() {
    final val = StorageHelper.getString(_frequencyKey);
    if (val == null) return BackupFrequency.off;
    return BackupFrequency.values.firstWhere(
      (e) => e.name == val,
      orElse: () => BackupFrequency.off,
    );
  }

  static Future<void> setFrequency(BackupFrequency freq) async {
    await StorageHelper.setString(_frequencyKey, freq.name);
    _scheduleAutoBackup();
  }

  static bool getWifiOnly() {
    return StorageHelper.getBool(_wifiOnlyKey) ?? true;
  }

  static Future<void> setWifiOnly(bool value) async {
    await StorageHelper.setBool(_wifiOnlyKey, value);
  }

  static DateTime? getLastAutoBackup() {
    final val = StorageHelper.getString(_lastAutoBackupKey);
    if (val == null) return null;
    return DateTime.tryParse(val);
  }

  static Future<void> _setLastAutoBackup(DateTime time) async {
    await StorageHelper.setString(_lastAutoBackupKey, time.toIso8601String());
  }

  static void _scheduleAutoBackup() {
    _autoBackupTimer?.cancel();
    final freq = getFrequency();
    if (freq == BackupFrequency.off) return;

    // Check every hour if backup is due
    _autoBackupTimer = Timer.periodic(
      const Duration(hours: 1),
      (_) => _checkAndRunAutoBackup(),
    );
  }

  static Future<void> _checkAndRunAutoBackup() async {
    if (!FirebaseService.isSignedIn) return;

    final freq = getFrequency();
    if (freq == BackupFrequency.off) return;

    final lastBackup = getLastAutoBackup();
    final now = DateTime.now();

    bool shouldBackup = false;
    if (lastBackup == null) {
      shouldBackup = true;
    } else {
      final diff = now.difference(lastBackup);
      switch (freq) {
        case BackupFrequency.daily:
          shouldBackup = diff.inHours >= 24;
          break;
        case BackupFrequency.weekly:
          shouldBackup = diff.inDays >= 7;
          break;
        case BackupFrequency.monthly:
          shouldBackup = diff.inDays >= 30;
          break;
        case BackupFrequency.off:
          break;
      }
    }

    if (shouldBackup) {
      await performAutoBackup();
    }
  }

  static Future<bool> performAutoBackup() async {
    try {
      final success = await FirebaseService.backupToCloud();
      if (success) {
        await _setLastAutoBackup(DateTime.now());
      }
      return success;
    } catch (e) {
      if (kDebugMode) print('Auto backup error: $e');
      return false;
    }
  }

  static void initialize() {
    _scheduleAutoBackup();
    // Run check immediately on startup
    Future.delayed(const Duration(seconds: 10), () {
      _checkAndRunAutoBackup();
    });
  }

  static void dispose() {
    _autoBackupTimer?.cancel();
  }

  static String frequencyLabel(BackupFrequency freq) {
    switch (freq) {
      case BackupFrequency.off:
        return 'off';
      case BackupFrequency.daily:
        return 'daily';
      case BackupFrequency.weekly:
        return 'weekly';
      case BackupFrequency.monthly:
        return 'monthly';
    }
  }

  static int getBackupDataSize() {
    final data = StorageHelper.exportAllData();
    final jsonStr = data.toString();
    return jsonStr.length;
  }

  static String formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

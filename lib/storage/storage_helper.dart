import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/student.dart';

class StorageHelper {
  static const String studentsBox = 'students';
  static const String paymentsBox = 'payments';
  static const String preferencesBox = 'preferences';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(studentsBox);
    await Hive.openBox(paymentsBox);
    await Hive.openBox(preferencesBox);
  }

  // ── Preferences ──
  static Box _prefs() => Hive.box(preferencesBox);

  static Future<void> setString(String key, String value) async =>
      await _prefs().put(key, value);

  static String? getString(String key) => _prefs().get(key);

  static Future<void> setBool(String key, bool value) async =>
      await _prefs().put(key, value);

  static bool? getBool(String key) => _prefs().get(key);

  static Future<void> setInt(String key, int value) async =>
      await _prefs().put(key, value);

  static int? getInt(String key) => _prefs().get(key);

  static Future<void> remove(String key) async => await _prefs().delete(key);

  static Future<void> saveMap(String key, Map<String, dynamic> data) async =>
      await _prefs().put(key, jsonEncode(data));

  static Map<String, dynamic>? getMap(String key) {
    final raw = _prefs().get(key);
    if (raw == null) return null;
    if (raw is String) {
      return Map<String, dynamic>.from(jsonDecode(raw));
    }
    return null;
  }

  // ── Students ──
  static Box _students() => Hive.box(studentsBox);

  static Future<void> saveStudent(Student student) async =>
      await _students().put(student.id, student.toJson());

  static List<Student> getAllStudents() => _students()
      .values
      .map((e) => Student.fromJson(Map<String, dynamic>.from(e)))
      .toList();

  static Student? getStudent(String id) {
    final data = _students().get(id);
    if (data != null) return Student.fromJson(Map<String, dynamic>.from(data));
    return null;
  }

  static Future<void> deleteStudent(String id) async =>
      await _students().delete(id);

  static Future<void> clearStudents() async => await _students().clear();

  // ── Payments ──
  static Box _payments() => Hive.box(paymentsBox);

  static String _paymentKey(String studentId, int year, int month) =>
      '${studentId}_${year}_$month';

  static Future<void> setPaymentStatus(
      String studentId, int year, int month, bool isPaid) async {
    await _payments().put(_paymentKey(studentId, year, month), isPaid);
  }

  static bool getPaymentStatus(String studentId, int year, int month) {
    return _payments().get(_paymentKey(studentId, year, month)) ?? false;
  }

  static Future<void> clearPayments() async => await _payments().clear();

  // ── Export / Import ──
  static Map<String, dynamic> exportAllData() {
    final students = <String, dynamic>{};
    for (final key in _students().keys) {
      students[key.toString()] = _students().get(key);
    }

    final payments = <String, dynamic>{};
    for (final key in _payments().keys) {
      payments[key.toString()] = _payments().get(key);
    }

    return {
      'students': students,
      'payments': payments,
      'exportDate': DateTime.now().toIso8601String(),
    };
  }

  static Future<void> importAllData(Map<String, dynamic> data) async {
    if (data.containsKey('students')) {
      await _students().clear();
      final students = Map<String, dynamic>.from(data['students']);
      for (final entry in students.entries) {
        await _students().put(entry.key, entry.value);
      }
    }

    if (data.containsKey('payments')) {
      await _payments().clear();
      final payments = Map<String, dynamic>.from(data['payments']);
      for (final entry in payments.entries) {
        await _payments().put(entry.key, entry.value);
      }
    }
  }
}


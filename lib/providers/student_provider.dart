import 'package:flutter/foundation.dart';
import '../models/student.dart';
import '../storage/storage_helper.dart';

class StudentProvider with ChangeNotifier {
  List<Student> _students = [];
  bool _isLoading = false;

  List<Student> get students => _students;
  bool get isLoading => _isLoading;

  Future<void> loadStudents() async {
    _isLoading = true;
    notifyListeners();

    try {
      _students = StorageHelper.getAllStudents();
      _students.sort((a, b) => a.name.compareTo(b.name));
    } catch (e) {
      if (kDebugMode) print('Error loading students: $e');
      _students = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addStudent(Student student) async {
    await StorageHelper.saveStudent(student);
    await loadStudents();
  }

  Future<void> updateStudent(Student student) async {
    await StorageHelper.saveStudent(student);
    await loadStudents();
  }

  Future<void> deleteStudent(String id) async {
    await StorageHelper.deleteStudent(id);
    await loadStudents();
  }

  Future<void> addAttendance(Student student, String date) async {
    final updated = student.copyWith(
      attendanceDates: [...student.attendanceDates, date],
    );
    await updateStudent(updated);
  }

  Future<void> removeAttendance(Student student, String date) async {
    final updated = student.copyWith(
      attendanceDates: student.attendanceDates.where((d) => d != date).toList(),
    );
    await updateStudent(updated);
  }

  Future<void> addNote(Student student, Note note) async {
    final updatedNotes = [...student.notes, note];
    updatedNotes.sort((a, b) => b.date.compareTo(a.date));
    await updateStudent(student.copyWith(notes: updatedNotes));
  }

  Future<void> updateNote(Student student, Note updatedNote) async {
    final updatedNotes = student.notes
        .map((n) => n.id == updatedNote.id ? updatedNote : n)
        .toList();
    updatedNotes.sort((a, b) => b.date.compareTo(a.date));
    await updateStudent(student.copyWith(notes: updatedNotes));
  }

  Future<void> deleteNote(Student student, String noteId) async {
    final updatedNotes = student.notes.where((n) => n.id != noteId).toList();
    await updateStudent(student.copyWith(notes: updatedNotes));
  }

  // Payment tracking
  bool isStudentPaid(String studentId, int year, int month) {
    return StorageHelper.getPaymentStatus(studentId, year, month);
  }

  Future<void> togglePayment(String studentId, int year, int month) async {
    final current = StorageHelper.getPaymentStatus(studentId, year, month);
    await StorageHelper.setPaymentStatus(studentId, year, month, !current);
    notifyListeners();
  }

  double get totalSalary =>
      _students.fold(0, (sum, s) => sum + s.salary);

  int paidStudentsCount(int year, int month) => _students
      .where((s) => StorageHelper.getPaymentStatus(s.id, year, month))
      .length;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:ttracker/models/student.dart';

void main() {
  group('Student Model Tests', () {
    test('Safe initial getter returns capitalized first letter of name', () {
      final student = Student(
        id: '1',
        name: 'john doe',
        noOfClasses: 12,
        salary: 5000,
      );
      expect(student.initial, 'J');
    });

    test('Safe initial getter handles empty name gracefully', () {
      final student = Student(
        id: '2',
        name: '',
        noOfClasses: 8,
        salary: 3000,
      );
      expect(student.initial, '?');
    });

    test('toJson and fromJson work correctly', () {
      final note = Note(
        id: 'n1',
        content: 'Bring math book',
        date: '2026-06-05',
        isCompleted: false,
      );

      final student = Student(
        id: '123',
        name: 'Alice',
        contactNo: '01700000000',
        noOfClasses: 10,
        salary: 4000,
        notes: [note],
        attendanceDates: ['2026-06-01', '2026-06-03'],
      );

      final json = student.toJson();
      final decoded = Student.fromJson(json);

      expect(decoded.id, '123');
      expect(decoded.name, 'Alice');
      expect(decoded.contactNo, '01700000000');
      expect(decoded.noOfClasses, 10);
      expect(decoded.salary, 4000.0);
      expect(decoded.notes.length, 1);
      expect(decoded.notes[0].content, 'Bring math book');
      expect(decoded.attendanceDates, ['2026-06-01', '2026-06-03']);
    });

    test('copyWith creates a new instance with updated values', () {
      final student = Student(
        id: '1',
        name: 'Bob',
        noOfClasses: 12,
        salary: 5000,
      );

      final updated = student.copyWith(
        name: 'Bobby',
        salary: 6000,
      );

      expect(updated.id, '1');
      expect(updated.name, 'Bobby');
      expect(updated.noOfClasses, 12);
      expect(updated.salary, 6000);
    });
  });

  group('Note Model Tests', () {
    test('copyWith updates fields correctly', () {
      final note = Note(
        id: '1',
        content: 'Original',
        date: '2026-06-05',
      );

      final updated = note.copyWith(
        content: 'Updated',
        isCompleted: true,
      );

      expect(updated.id, '1');
      expect(updated.content, 'Updated');
      expect(updated.isCompleted, true);
    });
  });
}

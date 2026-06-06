class Note {
  final String id;
  final String content;
  final String date;
  final bool isCompleted;

  Note({
    required this.id,
    required this.content,
    required this.date,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'date': date,
        'isCompleted': isCompleted,
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] ?? '',
        content: json['content'] ?? '',
        date: json['date'] ?? '',
        isCompleted: json['isCompleted'] ?? false,
      );

  Note copyWith({String? id, String? content, String? date, bool? isCompleted}) =>
      Note(
        id: id ?? this.id,
        content: content ?? this.content,
        date: date ?? this.date,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}

class Student {
  final String id;
  final String name;
  final String contactNo;
  final int noOfClasses;
  final double salary;
  final List<Note> notes;
  final List<String> attendanceDates;

  Student({
    required this.id,
    required this.name,
    this.contactNo = '',
    required this.noOfClasses,
    required this.salary,
    this.notes = const [],
    this.attendanceDates = const [],
  });

  /// Safe initial for avatar display — never crashes on empty name.
  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'contactNo': contactNo,
        'noOfClasses': noOfClasses,
        'salary': salary,
        'notes': notes.map((n) => n.toJson()).toList(),
        'attendanceDates': attendanceDates,
      };

  factory Student.fromJson(Map<String, dynamic> json) {
    List<Note> parseNotes(dynamic data) {
      if (data == null) return [];
      if (data is List) return data.map((e) => Note.fromJson(Map<String, dynamic>.from(e))).toList();
      return [];
    }

    List<String> parseStrings(dynamic data) {
      if (data == null) return [];
      if (data is List) return data.map((e) => e.toString()).toList();
      return [];
    }

    return Student(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      contactNo: json['contactNo'] ?? '',
      noOfClasses: json['noOfClasses'] ?? 0,
      salary: (json['salary'] ?? 0).toDouble(),
      notes: parseNotes(json['notes']),
      attendanceDates: parseStrings(json['attendanceDates']),
    );
  }

  Student copyWith({
    String? id,
    String? name,
    String? contactNo,
    int? noOfClasses,
    double? salary,
    List<Note>? notes,
    List<String>? attendanceDates,
  }) =>
      Student(
        id: id ?? this.id,
        name: name ?? this.name,
        contactNo: contactNo ?? this.contactNo,
        noOfClasses: noOfClasses ?? this.noOfClasses,
        salary: salary ?? this.salary,
        notes: notes ?? this.notes,
        attendanceDates: attendanceDates ?? this.attendanceDates,
      );
}

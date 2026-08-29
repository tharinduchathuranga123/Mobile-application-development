// CONTROLLER layer – Mediates between StudentRepository (Model) and the
// student-related Views. Holds all student state and exposes actions.
import 'package:flutter/foundation.dart';

import '../models/student.dart';
import '../repositories/student_repository.dart';

class StudentController extends ChangeNotifier {
  StudentController(this._repository);

  final StudentRepository _repository;

  // ── Queries ──────────────────────────────────────────────────────────────

  /// All students currently held in the repository.
  List<Student> get students => _repository.students;

  /// Total number of registered students.
  int get totalStudents => _repository.count;

  /// Number of students with status == 'Active'.
  int get activeStudentCount => _repository.activeStudentCount;

  /// Returns students whose ID, name, or programme matches [query].
  List<Student> filteredStudents(String query) {
    if (query.isEmpty) return students;
    final String search = query.toLowerCase();
    return students.where((Student s) {
      return s.id.toLowerCase().contains(search) ||
          s.name.toLowerCase().contains(search) ||
          s.program.toLowerCase().contains(search);
    }).toList();
  }

  // ── Commands ─────────────────────────────────────────────────────────────

  /// Registers a new student and notifies listeners.
  void addStudent(Student student) {
    _repository.add(student);
    notifyListeners();
  }

  /// Updates an existing student record and notifies listeners.
  void updateStudent(Student student) {
    _repository.update(student);
    notifyListeners();
  }

  /// Removes a student by [studentId] and notifies listeners.
  void removeStudent(String studentId) {
    _repository.remove(studentId);
    notifyListeners();
  }
}

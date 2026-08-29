// CONTROLLER layer – Mediates between EnrollmentService (Model) and the
// enrollment-related Views. Holds all enrollment state and exposes actions.
import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../services/enrollment_service.dart';

class EnrollmentController extends ChangeNotifier {
  EnrollmentController(this._service);

  final EnrollmentService _service;

  // ── Queries ──────────────────────────────────────────────────────────────

  /// Total number of active student-course links across all students.
  int get totalEnrollments => _service.totalEnrollments;

  /// Returns the list of [Course] objects the given student is enrolled in.
  List<Course> enrolledCoursesForStudent(String studentId) {
    return _service.enrolledCoursesForStudent(studentId);
  }

  // ── Commands ─────────────────────────────────────────────────────────────

  /// Enrolls [studentId] into [courseId].
  /// Returns `true` on success, `false` if already enrolled.
  bool enrollStudent(String studentId, String courseId) {
    final bool result = _service.enrollStudent(studentId, courseId);
    if (result) {
      notifyListeners();
    }
    return result;
  }

  /// Removes the enrollment link between [studentId] and [courseId].
  void removeEnrollment(String studentId, String courseId) {
    _service.removeEnrollment(studentId, courseId);
    notifyListeners();
  }

  /// Removes all enrollments for a student (called when a student is deleted).
  void removeStudentEnrollments(String studentId) {
    _service.removeStudentEnrollments(studentId);
    notifyListeners();
  }

  /// Removes all enrollments for a course (called when a course is deleted).
  void removeCourseEnrollments(String courseId) {
    _service.removeCourseEnrollments(courseId);
    notifyListeners();
  }
}

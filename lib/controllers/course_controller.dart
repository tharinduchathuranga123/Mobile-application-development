// CONTROLLER layer – Mediates between CourseRepository (Model) and the
// course-related Views. Holds all course state and exposes actions.
import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

class CourseController extends ChangeNotifier {
  CourseController(this._repository);

  final CourseRepository _repository;

  // ── Queries ──────────────────────────────────────────────────────────────

  /// All courses currently held in the repository.
  List<Course> get courses => _repository.courses;

  /// Total number of available courses.
  int get totalCourses => _repository.count;

  /// Returns courses whose ID, name, or instructor matches [query].
  List<Course> filteredCourses(String query) {
    if (query.isEmpty) return courses;
    final String search = query.toLowerCase();
    return courses.where((Course c) {
      return c.id.toLowerCase().contains(search) ||
          c.name.toLowerCase().contains(search) ||
          c.instructor.toLowerCase().contains(search);
    }).toList();
  }

  // ── Commands ─────────────────────────────────────────────────────────────

  /// Adds a new course and notifies listeners.
  void addCourse(Course course) {
    _repository.add(course);
    notifyListeners();
  }

  /// Updates an existing course and notifies listeners.
  void updateCourse(Course course) {
    _repository.update(course);
    notifyListeners();
  }

  /// Removes a course by [courseId] and notifies listeners.
  void removeCourse(String courseId) {
    _repository.remove(courseId);
    notifyListeners();
  }
}

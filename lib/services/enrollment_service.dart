// MODEL layer – Business logic for student-course enrollment management.
import '../models/course.dart';
import '../repositories/course_repository.dart';

class EnrollmentService {
  EnrollmentService({required CourseRepository courseRepository})
      : _courseRepository = courseRepository,
        _enrollments = <String, List<String>>{};

  final CourseRepository _courseRepository;
  final Map<String, List<String>> _enrollments;

  int get totalEnrollments => _enrollments.values
      .fold<int>(0, (int sum, List<String> ids) => sum + ids.length);

  bool enrollStudent(String studentId, String courseId) {
    final List<String> current =
        _enrollments.putIfAbsent(studentId, () => <String>[]);
    if (current.contains(courseId)) {
      return false;
    }
    current.add(courseId);
    return true;
  }

  void removeEnrollment(String studentId, String courseId) {
    final List<String>? current = _enrollments[studentId];
    if (current == null) {
      return;
    }
    current.remove(courseId);
    if (current.isEmpty) {
      _enrollments.remove(studentId);
    }
  }

  List<Course> enrolledCoursesForStudent(String studentId) {
    final List<String>? courseIds = _enrollments[studentId];
    if (courseIds == null) {
      return <Course>[];
    }
    return courseIds
        .map((String courseId) => _courseRepository.courseById(courseId))
        .whereType<Course>()
        .toList();
  }

  void removeStudentEnrollments(String studentId) {
    _enrollments.remove(studentId);
  }

  void removeCourseEnrollments(String courseId) {
    _enrollments.forEach((String studentId, List<String> courseIds) {
      courseIds.remove(courseId);
    });
    _enrollments.removeWhere(
        (String studentId, List<String> courseIds) => courseIds.isEmpty);
  }
}

// MODEL layer – Data access for Course records.
import '../models/course.dart';

class CourseRepository {
  CourseRepository._(this._courses);

  factory CourseRepository.seeded() => CourseRepository._(<Course>[
        const Course(
          id: 'COURSE-001',
          name: 'Software Engineering',
          instructor: 'Dr. Amal Jayasinghe',
          credits: 3,
          description: 'Core software development principles',
        ),
        const Course(
          id: 'COURSE-002',
          name: 'Database Systems',
          instructor: 'Prof. Nirosha',
          credits: 3,
          description: 'Relational database design and SQL',
        ),
      ]);

  final List<Course> _courses;

  List<Course> get courses => List<Course>.unmodifiable(_courses);

  int get count => _courses.length;

  void add(Course course) {
    _courses.add(course);
  }

  void update(Course course) {
    final int index = _courses.indexWhere((Course item) => item.id == course.id);
    if (index != -1) {
      _courses[index] = course;
    }
  }

  void remove(String courseId) {
    _courses.removeWhere((Course course) => course.id == courseId);
  }

  Course? courseById(String courseId) {
    for (final Course course in _courses) {
      if (course.id == courseId) {
        return course;
      }
    }
    return null;
  }
}

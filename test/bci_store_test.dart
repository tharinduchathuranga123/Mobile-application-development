import 'package:bci_management_system/models/course.dart';
import 'package:bci_management_system/models/student.dart';
import 'package:bci_management_system/state/bci_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BciStore course and enrollment behavior', () {
    late BciStore store;

    setUp(() {
      store = BciStore();
    });

    test('adds, updates, and removes courses', () {
      const Course course = Course(
        id: 'C-101',
        name: 'Algorithms',
        instructor: 'Dr. Silva',
        credits: 3,
        description: 'Core course',
      );

      store.addCourse(course);
      expect(store.courses.any((Course item) => item.id == course.id), isTrue);

      const Course updated = Course(
        id: 'C-101',
        name: 'Advanced Algorithms',
        instructor: 'Dr. Silva',
        credits: 4,
        description: 'Updated',
      );
      store.updateCourse(updated);
      expect(
          store.courses.singleWhere((Course item) => item.id == course.id).name,
          'Advanced Algorithms');

      store.removeCourse(course.id);
      expect(store.courses.any((Course item) => item.id == course.id), isFalse);
    });

    test('prevents duplicate enrollments and tracks totals', () {
      const Student student = Student(
        id: 'S-100',
        name: 'Test Student',
        email: 'test@example.com',
        program: 'Software Engineering',
        intake: '2026',
        status: 'Active',
      );
      store.addStudent(student);

      const Course course = Course(
        id: 'C-200',
        name: 'Database Systems',
        instructor: 'Prof. Kumar',
        credits: 3,
        description: 'DB',
      );
      store.addCourse(course);

      expect(store.enrollStudent(student.id, course.id), isTrue);
      expect(store.enrollStudent(student.id, course.id), isFalse);
      expect(store.enrolledCoursesForStudent(student.id).length, 1);
      expect(store.totalEnrollments, 1);

      store.removeEnrollment(student.id, course.id);
      expect(store.enrolledCoursesForStudent(student.id), isEmpty);
    });
  });
}
//comment

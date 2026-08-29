// Tests updated to use the MVC controller and repository layer instead of
// the removed BciStore. Each controller is wired manually with its repository
// and service — matching the same wiring done in main.dart.
import 'package:bci_management_system/controllers/course_controller.dart';
import 'package:bci_management_system/controllers/enrollment_controller.dart';
import 'package:bci_management_system/controllers/student_controller.dart';
import 'package:bci_management_system/models/course.dart';
import 'package:bci_management_system/models/student.dart';
import 'package:bci_management_system/repositories/course_repository.dart';
import 'package:bci_management_system/repositories/student_repository.dart';
import 'package:bci_management_system/services/enrollment_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MVC Controllers – course and enrollment behavior', () {
    late StudentController studentController;
    late CourseController courseController;
    late EnrollmentController enrollmentController;

    setUp(() {
      // Wire the Model layer (repositories + services).
      final StudentRepository studentRepo = StudentRepository.seeded();
      final CourseRepository courseRepo = CourseRepository.seeded();
      final EnrollmentService enrollmentService =
          EnrollmentService(courseRepository: courseRepo);

      // Wire the Controller layer.
      studentController = StudentController(studentRepo);
      courseController = CourseController(courseRepo);
      enrollmentController = EnrollmentController(enrollmentService);
    });

    test('CourseController: adds, updates, and removes courses', () {
      const Course course = Course(
        id: 'C-101',
        name: 'Algorithms',
        instructor: 'Dr. Silva',
        credits: 3,
        description: 'Core course',
      );

      courseController.addCourse(course);
      expect(
          courseController.courses.any((Course item) => item.id == course.id),
          isTrue);

      const Course updated = Course(
        id: 'C-101',
        name: 'Advanced Algorithms',
        instructor: 'Dr. Silva',
        credits: 4,
        description: 'Updated',
      );
      courseController.updateCourse(updated);
      expect(
          courseController.courses
              .singleWhere((Course item) => item.id == course.id)
              .name,
          'Advanced Algorithms');

      courseController.removeCourse(course.id);
      expect(
          courseController.courses.any((Course item) => item.id == course.id),
          isFalse);
    });

    test(
        'EnrollmentController: prevents duplicate enrollments and tracks totals',
        () {
      const Student student = Student(
        id: 'S-100',
        name: 'Test Student',
        email: 'test@example.com',
        program: 'Software Engineering',
        intake: '2026',
        status: 'Active',
      );
      studentController.addStudent(student);

      const Course course = Course(
        id: 'C-200',
        name: 'Database Systems',
        instructor: 'Prof. Kumar',
        credits: 3,
        description: 'DB',
      );
      courseController.addCourse(course);

      expect(enrollmentController.enrollStudent(student.id, course.id), isTrue);
      expect(
          enrollmentController.enrollStudent(student.id, course.id), isFalse);
      expect(
          enrollmentController
              .enrolledCoursesForStudent(student.id)
              .length,
          1);
      expect(enrollmentController.totalEnrollments, 1);

      enrollmentController.removeEnrollment(student.id, course.id);
      expect(
          enrollmentController.enrolledCoursesForStudent(student.id), isEmpty);
    });
  });
}

import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../models/employee.dart';
import '../models/student.dart';
import '../repositories/course_repository.dart';
import '../repositories/employee_repository.dart';
import '../repositories/student_repository.dart';
import 'enrollment_service.dart';
import 'payroll_service.dart';

class BciStore extends ChangeNotifier {
  BciStore()
      : _studentRepository = StudentRepository.seeded(),
        _courseRepository = CourseRepository.seeded(),
        _employeeRepository = EmployeeRepository.seeded() {
    _enrollmentService = EnrollmentService(courseRepository: _courseRepository);
    _payrollService = PayrollService(_employeeRepository);
  }

  final StudentRepository _studentRepository;
  final CourseRepository _courseRepository;
  final EmployeeRepository _employeeRepository;
  late final EnrollmentService _enrollmentService;
  late final PayrollService _payrollService;

  List<Student> get students => _studentRepository.students;
  List<Employee> get employees => _employeeRepository.employees;
  List<Course> get courses => _courseRepository.courses;

  int get activeStudentCount => _studentRepository.activeStudentCount;
  int get totalStudents => _studentRepository.count;
  int get totalCourses => _courseRepository.count;
  int get totalEnrollments => _enrollmentService.totalEnrollments;
  double get monthlyPayrollTotal => _payrollService.monthlyPayrollTotal;

  void addStudent(Student student) {
    _studentRepository.add(student);
    // ignore: avoid_print
    print('DEBUG: addStudent called for ${student.name}');
    notifyListeners();
  }

  void updateStudent(Student student) {
    final int index = _studentRepository.students
        .indexWhere((Student item) => item.id == student.id);
    if (index != -1) {
      _studentRepository.update(student);
      notifyListeners();
    }
  }

  void removeStudent(String studentId) {
    _studentRepository.remove(studentId);
    _enrollmentService.removeStudentEnrollments(studentId);
    notifyListeners();
  }

  void addEmployee(Employee employee) {
    _employeeRepository.add(employee);
    notifyListeners();
  }

  void removeEmployee(String employeeId) {
    _employeeRepository.remove(employeeId);
    notifyListeners();
  }

  void addCourse(Course course) {
    _courseRepository.add(course);
    notifyListeners();
  }

  void updateCourse(Course course) {
    final int index = _courseRepository.courses
        .indexWhere((Course item) => item.id == course.id);
    if (index != -1) {
      _courseRepository.update(course);
      notifyListeners();
    }
  }

  void removeCourse(String courseId) {
    _courseRepository.remove(courseId);
    _enrollmentService.removeCourseEnrollments(courseId);
    notifyListeners();
  }

  bool enrollStudent(String studentId, String courseId) {
    final bool result = _enrollmentService.enrollStudent(studentId, courseId);
    if (result) {
      notifyListeners();
    }
    return result;
  }

  void removeEnrollment(String studentId, String courseId) {
    _enrollmentService.removeEnrollment(studentId, courseId);
    notifyListeners();
  }

  List<Course> enrolledCoursesForStudent(String studentId) {
    return _enrollmentService.enrolledCoursesForStudent(studentId);
  }
}

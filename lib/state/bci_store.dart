import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../models/employee.dart';
import '../models/student.dart';

class BciStore extends ChangeNotifier {
  final List<Student> _students = <Student>[
    const Student(
      id: 'BCI-2026-001',
      name: 'Ayesha Perera',
      email: 'ayesha@students.bci.lk',
      program: 'BSc Software Engineering',
      intake: 'February 2026',
      status: 'Active',
    ),
    const Student(
      id: 'BCI-2026-002',
      name: 'Nimal Fernando',
      email: 'nimal@students.bci.lk',
      program: 'BSc Information Technology',
      intake: 'February 2026',
      status: 'Active',
    ),
    const Student(
      id: 'BCI-2025-118',
      name: 'Tharushi Silva',
      email: 'tharushi@students.bci.lk',
      program: 'BSc Computer Science',
      intake: 'September 2025',
      status: 'Active',
    ),
  ];

  final List<Employee> _employees = <Employee>[
    const Employee(
      id: 'EMP-001',
      name: 'Dr. Amal Jayasinghe',
      department: 'School of Computing',
      designation: 'Senior Lecturer',
      basicSalary: 185000,
      allowances: 35000,
      overtime: 12000,
      deductions: 8500,
      tax: 17500,
    ),
    const Employee(
      id: 'EMP-002',
      name: 'Rashmi Perera',
      department: 'Finance',
      designation: 'Finance Officer',
      basicSalary: 125000,
      allowances: 22000,
      overtime: 6500,
      deductions: 5000,
      tax: 9500,
    ),
    const Employee(
      id: 'EMP-003',
      name: 'Kamal Fernando',
      department: 'Administration',
      designation: 'Management Assistant',
      basicSalary: 95000,
      allowances: 18000,
      overtime: 8000,
      deductions: 3500,
      tax: 4200,
    ),
  ];

  final List<Course> _courses = <Course>[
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
  ];

  final Map<String, List<String>> _enrollments = <String, List<String>>{};

  List<Student> get students => List<Student>.unmodifiable(_students);
  List<Employee> get employees => List<Employee>.unmodifiable(_employees);
  List<Course> get courses => List<Course>.unmodifiable(_courses);

  int get activeStudentCount =>
      _students.where((Student student) => student.status == 'Active').length;

  int get totalStudents => _students.length;

  int get totalCourses => _courses.length;

  int get totalEnrollments => _enrollments.values
      .fold<int>(0, (int sum, List<String> ids) => sum + ids.length);

  double get monthlyPayrollTotal => _employees.fold<double>(
        0,
        (double sum, Employee employee) => sum + employee.netSalary,
      );

  void addStudent(Student student) {
    _students.insert(0, student);
    // ignore: avoid_print
    print('DEBUG: addStudent called for ${student.name}');
    notifyListeners();
  }

  void updateStudent(Student student) {
    final int index =
        _students.indexWhere((Student item) => item.id == student.id);
    if (index != -1) {
      _students[index] = student;
      notifyListeners();
    }
  }

  void removeStudent(String studentId) {
    _students.removeWhere((Student student) => student.id == studentId);
    _enrollments.remove(studentId);
    notifyListeners();
  }

  void addEmployee(Employee employee) {
    _employees.add(employee);
    notifyListeners();
  }

  void removeEmployee(String employeeId) {
    _employees.removeWhere((Employee employee) => employee.id == employeeId);
    notifyListeners();
  }

  void addCourse(Course course) {
    _courses.add(course);
    notifyListeners();
  }

  void updateCourse(Course course) {
    final int index =
        _courses.indexWhere((Course item) => item.id == course.id);
    if (index != -1) {
      _courses[index] = course;
      notifyListeners();
    }
  }

  void removeCourse(String courseId) {
    _courses.removeWhere((Course course) => course.id == courseId);
    _enrollments.forEach((String studentId, List<String> courseIds) {
      courseIds.remove(courseId);
    });
    _enrollments.removeWhere(
        (String studentId, List<String> courseIds) => courseIds.isEmpty);
    notifyListeners();
  }

  bool enrollStudent(String studentId, String courseId) {
    final List<String> current =
        _enrollments.putIfAbsent(studentId, () => <String>[]);
    if (current.contains(courseId)) {
      return false;
    }
    current.add(courseId);
    notifyListeners();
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
    notifyListeners();
  }

  List<Course> enrolledCoursesForStudent(String studentId) {
    final List<String>? courseIds = _enrollments[studentId];
    if (courseIds == null) {
      return <Course>[];
    }
    return _courses
        .where((Course course) => courseIds.contains(course.id))
        .toList();
  }
}

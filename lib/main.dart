import 'package:flutter/material.dart';

import 'controllers/course_controller.dart';
import 'controllers/enrollment_controller.dart';
import 'controllers/payroll_controller.dart';
import 'controllers/student_controller.dart';
import 'repositories/course_repository.dart';
import 'repositories/employee_repository.dart';
import 'repositories/student_repository.dart';
import 'services/enrollment_service.dart';
import 'services/payroll_service.dart';
import 'views/home_shell.dart';

void main() {
  runApp(const BciManagementApp());
}

class BciManagementApp extends StatefulWidget {
  const BciManagementApp({super.key});

  @override
  State<BciManagementApp> createState() => _BciManagementAppState();
}

class _BciManagementAppState extends State<BciManagementApp> {
  // ── Model layer: repositories and services ─────────────────────────────────
  final StudentRepository _studentRepository = StudentRepository.seeded();
  final CourseRepository _courseRepository = CourseRepository.seeded();
  final EmployeeRepository _employeeRepository = EmployeeRepository.seeded();

  late final EnrollmentService _enrollmentService;
  late final PayrollService _payrollService;

  // ── Controller layer ───────────────────────────────────────────────────────
  late final StudentController _studentController;
  late final CourseController _courseController;
  late final EnrollmentController _enrollmentController;
  late final PayrollController _payrollController;

  @override
  void initState() {
    super.initState();

    // Wire services with shared repository instances.
    _enrollmentService =
        EnrollmentService(courseRepository: _courseRepository);
    _payrollService = PayrollService(_employeeRepository);

    // Wire controllers with their respective repositories / services.
    _studentController = StudentController(_studentRepository);
    _courseController = CourseController(_courseRepository);
    _enrollmentController = EnrollmentController(_enrollmentService);
    _payrollController =
        PayrollController(_employeeRepository, _payrollService);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BCI Management System',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF173B63)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
        ),
      ),
      // ── View layer: HomeShell receives controllers only ────────────────────
      home: HomeShell(
        studentController: _studentController,
        courseController: _courseController,
        enrollmentController: _enrollmentController,
        payrollController: _payrollController,
      ),
    );
  }
}

// VIEW layer – Root navigation shell.
// Listens to all controllers via AnimatedBuilder and wires the top-level
// navigation (NavigationRail on wide screens, NavigationBar on mobile).
import 'package:flutter/material.dart';

import '../controllers/course_controller.dart';
import '../controllers/enrollment_controller.dart';
import '../controllers/payroll_controller.dart';
import '../controllers/student_controller.dart';
import 'courses_view.dart';
import 'dashboard_view.dart';
import 'enrollments_view.dart';
import 'payroll_view.dart';
import 'students_view.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.studentController,
    required this.courseController,
    required this.enrollmentController,
    required this.payrollController,
  });

  final StudentController studentController;
  final CourseController courseController;
  final EnrollmentController enrollmentController;
  final PayrollController payrollController;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  // Stable keys preserve each page's state across navigation changes.
  final GlobalKey _dashboardKey = GlobalKey();
  final GlobalKey _studentsKey = GlobalKey();
  final GlobalKey _coursesKey = GlobalKey();
  final GlobalKey _enrollmentsKey = GlobalKey();
  final GlobalKey _payrollKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    // Rebuilds whenever any controller notifies — single rebuild point.
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        widget.studentController,
        widget.courseController,
        widget.enrollmentController,
        widget.payrollController,
      ]),
      builder: (BuildContext context, Widget? child) {
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 900;

            final List<Widget> pages = <Widget>[
              DashboardView(
                key: _dashboardKey,
                studentController: widget.studentController,
                courseController: widget.courseController,
                enrollmentController: widget.enrollmentController,
                payrollController: widget.payrollController,
              ),
              StudentsView(
                key: _studentsKey,
                studentController: widget.studentController,
                enrollmentController: widget.enrollmentController,
              ),
              CoursesView(
                key: _coursesKey,
                courseController: widget.courseController,
                enrollmentController: widget.enrollmentController,
              ),
              EnrollmentsView(
                key: _enrollmentsKey,
                studentController: widget.studentController,
                courseController: widget.courseController,
                enrollmentController: widget.enrollmentController,
              ),
              PayrollView(
                key: _payrollKey,
                payrollController: widget.payrollController,
              ),
            ];

            if (wide) {
              return Scaffold(
                appBar: AppBar(
                  title: const Text('BCI Integrated Management System'),
                ),
                body: Row(
                  children: <Widget>[
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (int index) {
                        setState(() => _selectedIndex = index);
                      },
                      labelType: NavigationRailLabelType.all,
                      destinations: const <NavigationRailDestination>[
                        NavigationRailDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard),
                          label: Text('Dashboard'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.school_outlined),
                          selectedIcon: Icon(Icons.school),
                          label: Text('Students'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.library_books_outlined),
                          selectedIcon: Icon(Icons.library_books),
                          label: Text('Courses'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.assignment_ind_outlined),
                          selectedIcon: Icon(Icons.assignment_ind),
                          label: Text('Enrollments'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.payments_outlined),
                          selectedIcon: Icon(Icons.payments),
                          label: Text('Payroll'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: IndexedStack(
                        index: _selectedIndex,
                        children: pages,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(
                title: const Text('BCI Management System'),
              ),
              body: IndexedStack(
                index: _selectedIndex,
                children: pages,
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (int index) {
                  setState(() => _selectedIndex = index);
                },
                destinations: const <NavigationDestination>[
                  NavigationDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    selectedIcon: Icon(Icons.dashboard),
                    label: 'Dashboard',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.school_outlined),
                    selectedIcon: Icon(Icons.school),
                    label: 'Students',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.library_books_outlined),
                    selectedIcon: Icon(Icons.library_books),
                    label: 'Courses',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.assignment_ind_outlined),
                    selectedIcon: Icon(Icons.assignment_ind),
                    label: 'Enrollments',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.payments_outlined),
                    selectedIcon: Icon(Icons.payments),
                    label: 'Payroll',
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

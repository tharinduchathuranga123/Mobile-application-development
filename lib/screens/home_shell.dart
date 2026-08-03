import 'package:flutter/material.dart';

import '../state/bci_store.dart';
import 'courses_screen.dart';
import 'dashboard_screen.dart';
import 'enrollments_screen.dart';
import 'payroll_screen.dart';
import 'students_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final BciStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final GlobalKey _dashboardKey = GlobalKey();
  final GlobalKey _studentsKey = GlobalKey();
  final GlobalKey _coursesKey = GlobalKey();
  final GlobalKey _enrollmentsKey = GlobalKey();
  final GlobalKey _payrollKey = GlobalKey();
  @override
  void didUpdateWidget(HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (BuildContext context, Widget? child) {
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 900;
            final List<Widget> pages = <Widget>[
              DashboardScreen(key: _dashboardKey, store: widget.store),
              StudentsScreen(key: _studentsKey, store: widget.store),
              CoursesScreen(key: _coursesKey, store: widget.store),
              EnrollmentsScreen(key: _enrollmentsKey, store: widget.store),
              PayrollScreen(key: _payrollKey, store: widget.store),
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

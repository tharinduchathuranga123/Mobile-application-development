// VIEW layer – Dashboard overview screen.
// Reads summary data from controllers; contains NO business logic.
import 'package:flutter/material.dart';

import '../controllers/enrollment_controller.dart';
import '../controllers/payroll_controller.dart';
import '../controllers/student_controller.dart';
import '../controllers/course_controller.dart';
import '../widgets/summary_card.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({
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
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Text(
          'BCI Management Dashboard',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'Student administration and monthly payroll overview',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int columns = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 600
                    ? 2
                    : 1;

            final double width =
                (constraints.maxWidth - ((columns - 1) * 12)) / columns;

            final List<Widget> cards = <Widget>[
              SummaryCard(
                title: 'Registered Students',
                value: studentController.totalStudents.toString(),
                subtitle:
                    '${studentController.activeStudentCount} active students',
                icon: Icons.school_outlined,
              ),
              SummaryCard(
                title: 'Courses',
                value: courseController.totalCourses.toString(),
                subtitle: 'Available academic offerings',
                icon: Icons.library_books_outlined,
              ),
              SummaryCard(
                title: 'Enrollments',
                value: enrollmentController.totalEnrollments.toString(),
                subtitle: 'Active student-course links',
                icon: Icons.assignment_ind_outlined,
              ),
            ];

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: cards
                  .map((Widget card) => SizedBox(width: width, child: card))
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'MVP Modules',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                const _ModuleRow(
                  icon: Icons.people_alt_outlined,
                  title: 'Student Management',
                  description:
                      'Register, search, view and remove student records.',
                ),
                const Divider(),
                const _ModuleRow(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Payroll Management',
                  description:
                      'Register employees and calculate gross and net salaries.',
                ),
                const Divider(),
                const _ModuleRow(
                  icon: Icons.cloud_outlined,
                  title: 'Backend Integration Ready',
                  description:
                      'Replace the in-memory store with Spring Boot REST APIs later.',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(description),
    );
  }
}

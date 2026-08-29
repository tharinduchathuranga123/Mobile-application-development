// VIEW layer – Student enrollment management screen.
// Delegates all data and mutations to StudentController, CourseController,
// and EnrollmentController; contains NO business logic of its own.
import 'package:flutter/material.dart';

import '../controllers/course_controller.dart';
import '../controllers/enrollment_controller.dart';
import '../controllers/student_controller.dart';
import '../models/course.dart';
import '../models/student.dart';

class EnrollmentsView extends StatefulWidget {
  const EnrollmentsView({
    super.key,
    required this.studentController,
    required this.courseController,
    required this.enrollmentController,
  });

  final StudentController studentController;
  final CourseController courseController;
  final EnrollmentController enrollmentController;

  @override
  State<EnrollmentsView> createState() => _EnrollmentsViewState();
}

class _EnrollmentsViewState extends State<EnrollmentsView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    // Filtering is delegated to the controller – the View only renders.
    final List<Student> students =
        widget.studentController.filteredStudents(_query);

    return Scaffold(
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Student Enrollment',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 14),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search students',
                    hintText: 'Search by ID, name or programme',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (String value) =>
                      setState(() => _query = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              itemCount: students.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                final Student student = students[index];
                final List<Course> enrolledCourses = widget
                    .enrollmentController
                    .enrolledCoursesForStudent(student.id);
                return Card(
                  key: Key('enrollmentStudent-${student.id}'),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                        child: Text(student.name.isEmpty
                            ? '?'
                            : student.name[0].toUpperCase())),
                    title: Text(student.name,
                        style:
                            const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${student.id}\n${student.program}'),
                    childrenPadding:
                        const EdgeInsets.fromLTRB(18, 0, 18, 16),
                    children: <Widget>[
                      if (enrolledCourses.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text('No enrolled courses yet.'),
                        )
                      else
                        ...enrolledCourses.map((Course course) => ListTile(
                              key: Key(
                                  'enrolledCourse-${student.id}-${course.id}'),
                              dense: true,
                              title: Text(course.name),
                              subtitle: Text(course.instructor),
                              trailing: IconButton(
                                icon: const Icon(
                                    Icons.remove_circle_outline),
                                onPressed: () => widget.enrollmentController
                                    .removeEnrollment(
                                        student.id, course.id),
                              ),
                            )),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () =>
                              _showEnrollmentDialog(student),
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Enroll Course'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEnrollmentDialog(Student student) async {
    final List<Course> enrolled =
        widget.enrollmentController.enrolledCoursesForStudent(student.id);
    final List<Course> availableCourses = widget.courseController.courses
        .where((Course course) => !enrolled.contains(course))
        .toList();

    if (availableCourses.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No available courses to enroll.')),
      );
      return;
    }

    final Course? selected = await showDialog<Course>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Enroll Course'),
        content: SizedBox(
          width: 480,
          child: DropdownButtonFormField<Course>(
            decoration: const InputDecoration(
                labelText: 'Select course',
                border: OutlineInputBorder()),
            items: availableCourses
                .map((Course course) => DropdownMenuItem<Course>(
                    value: course, child: Text(course.name)))
                .toList(),
            onChanged: (Course? value) {
              Navigator.pop(dialogContext, value);
            },
          ),
        ),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
        ],
      ),
    );

    if (selected != null) {
      if (!mounted) return;
      final bool added = widget.enrollmentController
          .enrollStudent(student.id, selected.id);
      if (!added) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('This course is already enrolled.')),
        );
      }
    }
  }
}

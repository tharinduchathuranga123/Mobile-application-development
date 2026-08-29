// VIEW layer – Student management screen.
// Delegates all data access and mutations to StudentController and
// EnrollmentController; contains NO business logic of its own.
import 'package:flutter/material.dart';

import '../controllers/enrollment_controller.dart';
import '../controllers/student_controller.dart';
import '../models/student.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/required_field.dart';
import '../widgets/search_field.dart';

class StudentsView extends StatefulWidget {
  const StudentsView({
    super.key,
    required this.studentController,
    required this.enrollmentController,
  });

  final StudentController studentController;
  final EnrollmentController enrollmentController;

  @override
  State<StudentsView> createState() => _StudentsViewState();
}

class _StudentsViewState extends State<StudentsView> {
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
                  'Student Management',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 14),
                SearchField(
                  label: 'Search students',
                  hint: 'Search by ID, name or programme',
                  onChanged: (String value) => setState(() => _query = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: students.isEmpty
                ? const Center(child: Text('No students found.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                    itemCount: students.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final Student student = students[index];
                      return Card(
                        child: ListTile(
                          key: Key('studentTile-${student.id}'),
                          leading: CircleAvatar(
                            child: Text(
                              student.name.isEmpty
                                  ? '?'
                                  : student.name[0].toUpperCase(),
                            ),
                          ),
                          title: Text(
                            student.name,
                            key: Key('studentName-${student.id}'),
                            style:
                                const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(student.id),
                              Text(student.program),
                              Text(student.email),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (String value) {
                              if (value == 'view') {
                                _showStudentDetails(student);
                              } else if (value == 'edit') {
                                _showAddStudentDialog(student: student);
                              } else if (value == 'delete') {
                                _confirmDelete(student);
                              }
                            },
                            itemBuilder: (_) =>
                                const <PopupMenuEntry<String>>[
                              PopupMenuItem<String>(
                                value: 'view',
                                child: Text('View'),
                              ),
                              PopupMenuItem<String>(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStudentDialog(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Student'),
      ),
    );
  }

  Future<void> _confirmDelete(Student student) async {
    final bool? confirmed = await showConfirmDialog(
      context,
      title: 'Delete student',
      message: 'Delete ${student.name} from the system?',
    );

    if (confirmed == true && mounted) {
      // Also cascade-remove all enrollments via EnrollmentController.
      widget.enrollmentController.removeStudentEnrollments(student.id);
      widget.studentController.removeStudent(student.id);
    }
  }

  Future<void> _showStudentDetails(Student student) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(student.name),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Student ID: ${student.id}'),
              const SizedBox(height: 8),
              Text('Email: ${student.email}'),
              const SizedBox(height: 8),
              Text('Programme: ${student.program}'),
              const SizedBox(height: 8),
              Text('Intake: ${student.intake}'),
              const SizedBox(height: 12),
              Text(
                'Assigned Courses:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              ...widget.enrollmentController
                  .enrolledCoursesForStudent(student.id)
                  .map(
                    (course) => Text('• ${course.name}'),
                  ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddStudentDialog({Student? student}) async {
    final Student? updatedStudent = await showDialog<Student>(
      context: context,
      builder: (BuildContext dialogContext) =>
          _StudentDialog(student: student),
    );

    if (updatedStudent != null && mounted) {
      if (student == null) {
        widget.studentController.addStudent(updatedStudent);
      } else {
        widget.studentController.updateStudent(updatedStudent);
      }
    }
  }
}

// ── Student form dialog ───────────────────────────────────────────────────────

class _StudentDialog extends StatefulWidget {
  const _StudentDialog({this.student});

  final Student? student;

  @override
  State<_StudentDialog> createState() => _StudentDialogState();
}

class _StudentDialogState extends State<_StudentDialog> {
  late final TextEditingController _idController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _programmeController;
  late final TextEditingController _intakeController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: widget.student?.id ?? '');
    _nameController = TextEditingController(text: widget.student?.name ?? '');
    _emailController =
        TextEditingController(text: widget.student?.email ?? '');
    _programmeController =
        TextEditingController(text: widget.student?.program ?? '');
    _intakeController =
        TextEditingController(text: widget.student?.intake ?? '');
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _programmeController.dispose();
    _intakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title:
          Text(widget.student == null ? 'Register Student' : 'Edit Student'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                RequiredField(controller: _idController, label: 'Student ID'),
                RequiredField(controller: _nameController, label: 'Full Name'),
                RequiredField(
                  controller: _emailController,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                ),
                RequiredField(
                  controller: _programmeController,
                  label: 'Programme',
                ),
                RequiredField(
                    controller: _intakeController, label: 'Intake'),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            FocusManager.instance.primaryFocus?.unfocus();
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              FocusManager.instance.primaryFocus?.unfocus();
              final Student result = Student(
                id: _idController.text.trim(),
                name: _nameController.text.trim(),
                email: _emailController.text.trim(),
                program: _programmeController.text.trim(),
                intake: _intakeController.text.trim(),
                status: widget.student?.status ?? 'Active',
              );
              Navigator.of(context).pop(result);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

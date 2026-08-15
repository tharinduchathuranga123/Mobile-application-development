import 'package:flutter/material.dart';

import '../models/course.dart';
import '../state/bci_store.dart';
import '../widgets/required_field.dart';
import '../widgets/search_field.dart';
import '../widgets/confirm_dialog.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key, required this.store});

  final BciStore store;

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final List<Course> courses = widget.store.courses.where((Course course) {
      final String search = _query.toLowerCase();
      return course.id.toLowerCase().contains(search) ||
          course.name.toLowerCase().contains(search) ||
          course.instructor.toLowerCase().contains(search);
    }).toList();

    return Scaffold(
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Course Management',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 14),
                SearchField(
                  label: 'Search courses',
                  hint: 'Search by ID, name or instructor',
                  onChanged: (String value) => setState(() => _query = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: courses.isEmpty
                ? const Center(child: Text('No courses found.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                    itemCount: courses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final Course course = courses[index];
                      return Card(
                        key: Key('courseTile-${course.id}'),
                        child: ListTile(
                          leading: CircleAvatar(
                              child: Text(course.name[0].toUpperCase())),
                          title: Text(course.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                              '${course.id}\n${course.instructor}\n${course.description}'),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (String value) {
                              if (value == 'edit') {
                                _showCourseDialog(course: course);
                              } else if (value == 'delete') {
                                _confirmDelete(course);
                              }
                            },
                            itemBuilder: (_) => const <PopupMenuEntry<String>>[
                              PopupMenuItem<String>(
                                  value: 'edit', child: Text('Edit')),
                              PopupMenuItem<String>(
                                  value: 'delete', child: Text('Delete')),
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
        onPressed: () => _showCourseDialog(),
        icon: const Icon(Icons.library_add_outlined),
        label: const Text('Add Course'),
      ),
    );
  }

  Future<void> _confirmDelete(Course course) async {
    final bool? confirmed = await showConfirmDialog(
      context,
      title: 'Delete course',
      message: 'Delete ${course.name} from the system?',
    );

    if (confirmed == true) {
      widget.store.removeCourse(course.id);
    }
  }

  Future<void> _showCourseDialog({Course? course}) async {
    final Course? resultCourse = await showDialog<Course>(
      context: context,
      builder: (BuildContext dialogContext) => _CourseDialog(course: course),
    );

    if (resultCourse != null && mounted) {
      if (course == null) {
        widget.store.addCourse(resultCourse);
      } else {
        widget.store.updateCourse(resultCourse);
      }
    }
  }
}

class _CourseDialog extends StatefulWidget {
  const _CourseDialog({super.key, this.course});

  final Course? course;

  @override
  State<_CourseDialog> createState() => _CourseDialogState();
}

class _CourseDialogState extends State<_CourseDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _idController;
  late final TextEditingController _nameController;
  late final TextEditingController _instructorController;
  late final TextEditingController _creditsController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: widget.course?.id ?? '');
    _nameController = TextEditingController(text: widget.course?.name ?? '');
    _instructorController =
        TextEditingController(text: widget.course?.instructor ?? '');
    _creditsController =
        TextEditingController(text: widget.course?.credits.toString() ?? '');
    _descriptionController =
        TextEditingController(text: widget.course?.description ?? '');
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _instructorController.dispose();
    _creditsController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.course == null ? 'Add Course' : 'Edit Course'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                RequiredField(controller: _idController, label: 'Course ID'),
                RequiredField(controller: _nameController, label: 'Course Name'),
                RequiredField(controller: _instructorController, label: 'Instructor'),
                RequiredField(controller: _creditsController, label: 'Credits', numeric: true),
                RequiredField(controller: _descriptionController, label: 'Description'),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
            },
            child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              FocusScope.of(context).unfocus();
              final Course newCourse = Course(
                id: _idController.text.trim(),
                name: _nameController.text.trim(),
                instructor: _instructorController.text.trim(),
                credits: int.parse(_creditsController.text.trim()),
                description: _descriptionController.text.trim(),
              );
              Navigator.pop(context, newCourse);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}


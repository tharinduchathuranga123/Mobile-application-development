// MODEL layer – Data access for Student records.
import '../models/student.dart';

class StudentRepository {
  StudentRepository._(this._students);

  factory StudentRepository.seeded() => StudentRepository._(<Student>[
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
      ]);

  final List<Student> _students;

  List<Student> get students => List<Student>.unmodifiable(_students);

  int get count => _students.length;

  int get activeStudentCount =>
      _students.where((Student student) => student.status == 'Active').length;

  void add(Student student) {
    _students.insert(0, student);
  }

  void update(Student student) {
    final int index =
        _students.indexWhere((Student item) => item.id == student.id);
    if (index != -1) {
      _students[index] = student;
    }
  }

  void remove(String studentId) {
    _students.removeWhere((Student student) => student.id == studentId);
  }

  Student? studentById(String studentId) {
    for (final Student student in _students) {
      if (student.id == studentId) {
        return student;
      }
    }
    return null;
  }
}

class Course {
  const Course({
    required this.id,
    required this.name,
    required this.instructor,
    required this.credits,
    required this.description,
  });

  final String id;
  final String name;
  final String instructor;
  final int credits;
  final String description;
}

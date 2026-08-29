// MODEL layer – Data access for Employee records.
import '../models/employee.dart';

class EmployeeRepository {
  EmployeeRepository._(this._employees);

  factory EmployeeRepository.seeded() => EmployeeRepository._(<Employee>[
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
      ]);

  final List<Employee> _employees;

  List<Employee> get employees => List<Employee>.unmodifiable(_employees);

  void add(Employee employee) {
    _employees.add(employee);
  }

  void remove(String employeeId) {
    _employees.removeWhere((Employee employee) => employee.id == employeeId);
  }
}

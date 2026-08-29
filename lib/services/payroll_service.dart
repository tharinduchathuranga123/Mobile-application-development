// MODEL layer – Business logic for payroll calculations.
import '../repositories/employee_repository.dart';

class PayrollService {
  PayrollService(this._employeeRepository);

  final EmployeeRepository _employeeRepository;

  double get monthlyPayrollTotal => _employeeRepository.employees.fold<double>(
        0,
        (double sum, employee) => sum + employee.netSalary,
      );
}

// CONTROLLER layer – Mediates between EmployeeRepository + PayrollService
// (Model) and the payroll-related Views. Holds all employee/payroll state
// and exposes actions.
import 'package:flutter/foundation.dart';

import '../models/employee.dart';
import '../repositories/employee_repository.dart';
import '../services/payroll_service.dart';

class PayrollController extends ChangeNotifier {
  PayrollController(this._repository, this._payrollService);

  final EmployeeRepository _repository;
  final PayrollService _payrollService;

  // ── Queries ──────────────────────────────────────────────────────────────

  /// All employees currently held in the repository.
  List<Employee> get employees => _repository.employees;

  /// Sum of net salaries across all employees for the current month.
  double get monthlyPayrollTotal => _payrollService.monthlyPayrollTotal;

  // ── Commands ─────────────────────────────────────────────────────────────

  /// Registers a new employee and notifies listeners.
  void addEmployee(Employee employee) {
    _repository.add(employee);
    notifyListeners();
  }

  /// Removes an employee by [employeeId] and notifies listeners.
  void removeEmployee(String employeeId) {
    _repository.remove(employeeId);
    notifyListeners();
  }
}

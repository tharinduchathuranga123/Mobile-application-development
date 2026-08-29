// VIEW layer – Payroll management screen.
// Delegates all data and mutations to PayrollController; contains
// NO business logic of its own.
import 'package:flutter/material.dart';

import '../controllers/payroll_controller.dart';
import '../models/employee.dart';

class PayrollView extends StatelessWidget {
  const PayrollView({super.key, required this.payrollController});

  final PayrollController payrollController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: <Widget>[
          Text(
            'Payroll Management',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Monthly salary calculation for BCI employees',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.payments_outlined, size: 38),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text('Total Net Payroll'),
                        Text(
                          _money(payrollController.monthlyPayrollTotal),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...payrollController.employees.map(
            (Employee employee) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                key: Key('employeeTile-${employee.id}'),
                child: ExpansionTile(
                  leading:
                      const CircleAvatar(child: Icon(Icons.badge_outlined)),
                  title: Text(
                    employee.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${employee.id} • ${employee.designation}\n${employee.department}',
                  ),
                  childrenPadding:
                      const EdgeInsets.fromLTRB(18, 0, 18, 16),
                  children: <Widget>[
                    _SalaryRow(
                        label: 'Basic Salary',
                        value: employee.basicSalary),
                    _SalaryRow(
                        label: 'Allowances', value: employee.allowances),
                    _SalaryRow(
                        label: 'Overtime', value: employee.overtime),
                    const Divider(),
                    _SalaryRow(
                      label: 'Gross Salary',
                      value: employee.grossSalary,
                      bold: true,
                    ),
                    _SalaryRow(
                        label: 'Other Deductions',
                        value: employee.deductions),
                    _SalaryRow(label: 'Tax', value: employee.tax),
                    const Divider(),
                    _SalaryRow(
                      label: 'Net Salary',
                      value: employee.netSalary,
                      bold: true,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () =>
                            _confirmDelete(context, employee),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Remove Employee'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEmployeeDialog(context),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Employee'),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, Employee employee) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Remove employee'),
        content: Text('Remove ${employee.name} and the payroll record?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      payrollController.removeEmployee(employee.id);
    }
  }

  Future<void> _showAddEmployeeDialog(BuildContext context) async {
    final Employee? newEmployee = await showDialog<Employee>(
      context: context,
      builder: (BuildContext dialogContext) => const _EmployeeDialog(),
    );

    if (newEmployee != null) {
      payrollController.addEmployee(newEmployee);
    }
  }

  static String _money(double value) => 'LKR ${value.toStringAsFixed(2)}';
}

// ── Salary breakdown row ──────────────────────────────────────────────────────

class _SalaryRow extends StatelessWidget {
  const _SalaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final double value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = bold
        ? Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            )
        : Theme.of(context).textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: style)),
          Text('LKR ${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}

// ── Employee form dialog ──────────────────────────────────────────────────────

class _EmployeeDialog extends StatefulWidget {
  const _EmployeeDialog({Key? key}) : super(key: key);

  @override
  State<_EmployeeDialog> createState() => _EmployeeDialogState();
}

class _EmployeeDialogState extends State<_EmployeeDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _idController;
  late final TextEditingController _nameController;
  late final TextEditingController _departmentController;
  late final TextEditingController _designationController;
  late final TextEditingController _basicController;
  late final TextEditingController _allowancesController;
  late final TextEditingController _overtimeController;
  late final TextEditingController _deductionsController;
  late final TextEditingController _taxController;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController();
    _nameController = TextEditingController();
    _departmentController = TextEditingController();
    _designationController = TextEditingController();
    _basicController = TextEditingController();
    _allowancesController = TextEditingController(text: '0');
    _overtimeController = TextEditingController(text: '0');
    _deductionsController = TextEditingController(text: '0');
    _taxController = TextEditingController(text: '0');
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _departmentController.dispose();
    _designationController.dispose();
    _basicController.dispose();
    _allowancesController.dispose();
    _overtimeController.dispose();
    _deductionsController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Employee and Payroll'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _TextEntry(
                    controller: _idController, label: 'Employee ID'),
                _TextEntry(
                    controller: _nameController, label: 'Full Name'),
                _TextEntry(
                    controller: _departmentController,
                    label: 'Department'),
                _TextEntry(
                    controller: _designationController,
                    label: 'Designation'),
                _TextEntry(
                  controller: _basicController,
                  label: 'Basic Salary (LKR)',
                  numeric: true,
                ),
                _TextEntry(
                  controller: _allowancesController,
                  label: 'Allowances (LKR)',
                  numeric: true,
                ),
                _TextEntry(
                  controller: _overtimeController,
                  label: 'Overtime (LKR)',
                  numeric: true,
                ),
                _TextEntry(
                  controller: _deductionsController,
                  label: 'Other Deductions (LKR)',
                  numeric: true,
                ),
                _TextEntry(
                  controller: _taxController,
                  label: 'Tax (LKR)',
                  numeric: true,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              FocusScope.of(context).unfocus();
              final Employee employee = Employee(
                id: _idController.text.trim(),
                name: _nameController.text.trim(),
                department: _departmentController.text.trim(),
                designation: _designationController.text.trim(),
                basicSalary:
                    double.parse(_basicController.text.trim()),
                allowances:
                    double.parse(_allowancesController.text.trim()),
                overtime:
                    double.parse(_overtimeController.text.trim()),
                deductions:
                    double.parse(_deductionsController.text.trim()),
                tax: double.parse(_taxController.text.trim()),
              );
              Navigator.pop(context, employee);
            }
          },
          child: const Text('Calculate and Save'),
        ),
      ],
    );
  }
}

// ── Reusable text-form field ──────────────────────────────────────────────────

class _TextEntry extends StatelessWidget {
  const _TextEntry({
    required this.controller,
    required this.label,
    this.numeric = false,
  });

  final TextEditingController controller;
  final String label;
  final bool numeric;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (String? value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required.';
          }
          if (numeric && double.tryParse(value.trim()) == null) {
            return 'Enter a valid numerical amount.';
          }
          return null;
        },
      ),
    );
  }
}

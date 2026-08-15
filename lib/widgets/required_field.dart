import 'package:flutter/material.dart';

class RequiredField extends StatelessWidget {
  const RequiredField({
    super.key,
    required this.controller,
    required this.label,
    this.keyboardType,
    this.numeric = false,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final bool numeric;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType ?? (numeric ? const TextInputType.numberWithOptions(decimal: false) : TextInputType.text),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (String? value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required.';
          }
          // Email validation if keyboardType indicates email input
          if (keyboardType == TextInputType.emailAddress && !value.contains('@')) {
            return 'Enter a valid email address.';
          }
          if (numeric && int.tryParse(value.trim()) == null) {
            return 'Enter a valid integer.';
          }
          return null;
        },
      ),
    );
  }
}

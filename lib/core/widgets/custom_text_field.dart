import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final void Function(String)? onChanged;
  final bool Function(String)? isDuplicate;

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.label,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.onChanged,
    this.isDuplicate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: (value) {
        if (validator != null) {
          final error = validator!(value);
          if (error != null) return error;
        }
        if (isDuplicate != null && value != null && value.isNotEmpty) {
          if (isDuplicate!(value)) {
            return "⚠️ الباركود موجود مسبقاً";
          }
        }
        return null;
      },
      onChanged: (value) {
        if (onChanged != null) onChanged!(value);
      },
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../utils/formatters.dart';

class DateField extends StatelessWidget {
  final String label;
  final DateTime value;
  final VoidCallback onTap;

  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        child: Text(formatDateFull(value), style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}

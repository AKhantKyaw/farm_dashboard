import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DatePickerField extends StatelessWidget {
  const DatePickerField({
    super.key,
    required this.controller,
    required this.label,
    this.initialDate,
  });

  final TextEditingController controller;
  final String label;
  final DateTime? initialDate;

  Future<void> _pickDate(BuildContext context) async {
    final parsed = DateTime.tryParse(controller.text);
    final today = DateTime.now();
    final firstDate = DateTime(1900);
    final lastDate = DateTime(2100);
    final candidate = parsed ?? initialDate ?? today;
    final selected = await showDatePicker(
      context: context,
      initialDate: candidate.isBefore(firstDate)
          ? firstDate
          : candidate.isAfter(lastDate)
          ? lastDate
          : candidate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (selected != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(selected);
    }
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    readOnly: true,
    onTap: () => _pickDate(context),
    decoration: InputDecoration(
      labelText: label,
      suffixIcon: IconButton(
        tooltip: 'ရက်ရွေးမည်',
        icon: const Icon(Icons.calendar_today_outlined),
        onPressed: () => _pickDate(context),
      ),
    ),
  );
}

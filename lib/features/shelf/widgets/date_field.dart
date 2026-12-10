import 'dart:async';

import 'package:flutter/material.dart';

/// A read-only field that opens the date picker; the keyboard never shows.
class DateField extends StatefulWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String? Function(DateTime?)? validator;

  static String format(DateTime? d) => d == null
      ? ''
      : '${d.year}-${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';

  @override
  State<DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<DateField> {
  late final _text = TextEditingController(
    text: DateField.format(widget.value),
  );

  @override
  void didUpdateWidget(DateField old) {
    super.didUpdateWidget(old);
    _text.text = DateField.format(widget.value);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.value ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) widget.onChanged(picked); // null = Cancel
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: _text,
    readOnly: true,
    decoration: InputDecoration(
      labelText: widget.label,
      suffixIcon: widget.value == null
          ? const Icon(Icons.calendar_today)
          : IconButton(
              tooltip: 'Clear',
              icon: const Icon(Icons.clear),
              onPressed: () => widget.onChanged(null),
            ),
    ),
    validator: (_) => widget.validator?.call(widget.value),
    onTap: () => unawaited(_pick()),
  );
}

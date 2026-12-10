import 'package:flutter/material.dart';

/// Disabled while the request is in flight: a double tap sends one request.
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.saving,
    required this.onSave,
    this.label = 'Save',
  });

  final bool saving;
  final VoidCallback onSave;
  final String label;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: saving ? null : onSave,
    child: saving
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  );
}

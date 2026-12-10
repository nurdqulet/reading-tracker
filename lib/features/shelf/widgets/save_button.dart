import 'package:flutter/material.dart';

/// Disabled while the request is in flight: a double tap sends one request.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.saving, required this.onSave});

  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: saving ? null : onSave,
    child: saving
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text('Save'),
  );
}

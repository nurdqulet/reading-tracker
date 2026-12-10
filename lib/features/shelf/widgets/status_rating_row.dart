import 'package:flutter/material.dart';

import '../reading_status.dart';

/// Two dropdowns side by side: reading status and a 1–5 rating.
class StatusRatingRow extends StatelessWidget {
  const StatusRatingRow({
    super.key,
    required this.status,
    required this.rating,
    required this.onStatus,
    required this.onRating,
  });

  final ReadingStatus status;
  final int? rating;
  final ValueChanged<ReadingStatus> onStatus;
  final ValueChanged<int?> onRating;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: DropdownButtonFormField<ReadingStatus>(
          initialValue: status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: [
            for (final s in ReadingStatus.values)
              DropdownMenuItem(value: s, child: Text(s.label)),
          ],
          onChanged: (s) => onStatus(s ?? status),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: DropdownButtonFormField<int?>(
          initialValue: rating,
          decoration: const InputDecoration(labelText: 'Rating'),
          items: [
            const DropdownMenuItem<int?>(value: null, child: Text('None')),
            for (var i = 1; i <= 5; i++)
              DropdownMenuItem<int?>(value: i, child: Text('★' * i)),
          ],
          onChanged: onRating,
        ),
      ),
    ],
  );
}

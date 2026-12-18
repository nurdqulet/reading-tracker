import 'package:flutter/material.dart';

/// One number with its meaning, and an optional bar.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.progress,
  });

  final IconData icon;
  final String value;
  final String label;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final bar = progress;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 16),
            // Expanded + wrap: the largest system font still fits.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: text.headlineSmall),
                  Text(label, style: text.bodyMedium),
                  if (bar != null) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: bar),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

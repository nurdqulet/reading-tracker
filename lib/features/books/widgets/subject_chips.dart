import 'package:flutter/material.dart';

/// The subject filter, sent to the API as `subject=`.
class SubjectChips extends StatelessWidget {
  const SubjectChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String?> onSelected;

  static const subjects = {
    'fantasy': 'Fantasy',
    'science_fiction': 'Sci-fi',
    'mystery': 'Mystery',
    'romance': 'Romance',
    'history': 'History',
    'biography': 'Biography',
  };

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      children: [
        for (final MapEntry(:key, :value) in subjects.entries)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(value),
              selected: selected == key,
              onSelected: (on) => onSelected(on ? key : null),
            ),
          ),
      ],
    ),
  );
}

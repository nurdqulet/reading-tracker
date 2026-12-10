import 'package:flutter/material.dart';

import '../entry_validators.dart';

/// Title, author and the two page counts. Controllers belong to the
/// form's State; this widget only lays the fields out.
class EntryTextFields extends StatelessWidget {
  const EntryTextFields({
    super.key,
    required this.title,
    required this.author,
    required this.totalPages,
    required this.pagesRead,
    required this.onChanged,
  });

  final TextEditingController title;
  final TextEditingController author;
  final TextEditingController totalPages;
  final TextEditingController pagesRead;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 12);
    return Column(
      children: [
        TextFormField(
          controller: title,
          decoration: const InputDecoration(labelText: 'Title'),
          textInputAction: TextInputAction.next,
          validator: EntryValidators.required,
          onChanged: (_) => onChanged(),
        ),
        gap,
        TextFormField(
          controller: author,
          decoration: const InputDecoration(labelText: 'Author'),
          textInputAction: TextInputAction.next,
          validator: EntryValidators.required,
          onChanged: (_) => onChanged(),
        ),
        gap,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: pagesRead,
                decoration: const InputDecoration(labelText: 'Pages read'),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                // depends on the other field: the error sits under this one
                validator: (v) => EntryValidators.pagesRead(v, totalPages.text),
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: totalPages,
                decoration: const InputDecoration(labelText: 'Total pages'),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: EntryValidators.pages,
                onChanged: (_) => onChanged(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../books/widgets/book_cover.dart';
import '../shelf_entry.dart';

/// One shelf entry: cover, title, progress bar (a derived value).
class ShelfTile extends StatelessWidget {
  const ShelfTile({super.key, required this.entry, required this.onTap});

  final ShelfEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: BookCover(url: entry.coverUrl, width: 40),
    title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${entry.author} · ${entry.progressLabel}'),
        const SizedBox(height: 4),
        LinearProgressIndicator(value: entry.progress),
      ],
    ),
    trailing: entry.rating == null ? null : Text('★' * (entry.rating ?? 0)),
    onTap: onTap,
  );
}

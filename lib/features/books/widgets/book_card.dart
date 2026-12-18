import 'package:flutter/material.dart';

import '../book.dart';
import '../../shelf/reading_status.dart';
import 'book_cover.dart';

/// The grid cell used on wide screens (600 px and more).
class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.onShelf,
  });

  final Book book;
  final VoidCallback onTap;

  /// From the join with the shelf; null when the book is not on it.
  final ReadingStatus? onShelf;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: FittedBox(child: BookCover(url: book.coverUrl, width: 80)),
            ),
            const SizedBox(height: 8),
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              book.authorLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (onShelf case final s?)
              Text(
                '✓ ${s.label}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
          ],
        ),
      ),
    ),
  );
}

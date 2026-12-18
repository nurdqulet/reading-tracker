import 'package:flutter/material.dart';

import '../book.dart';
import '../../shelf/reading_status.dart';
import 'book_cover.dart';

class BookTile extends StatelessWidget {
  const BookTile({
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
  Widget build(BuildContext context) => ListTile(
    leading: BookCover(url: book.coverUrl, width: 40),
    title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      [book.authorLine, ?book.firstPublishYear?.toString()].join(' · '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: switch (onShelf) {
      final s? => Chip(
        label: Text(s.label),
        visualDensity: VisualDensity.compact,
      ),
      null => null,
    },
    onTap: onTap,
  );
}

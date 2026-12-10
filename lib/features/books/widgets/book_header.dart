import 'package:flutter/material.dart';

import '../book.dart';
import 'book_cover.dart';

/// Cover, title, authors, year and pages: all known from the list already.
class BookHeader extends StatelessWidget {
  const BookHeader({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookCover(url: book.coverUrl, width: 96),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(book.title, style: text.titleLarge),
              const SizedBox(height: 4),
              Text(book.authorLine, style: text.titleSmall),
              const SizedBox(height: 8),
              if (book.firstPublishYear case final y?)
                Text('First published $y'),
              if (book.pages case final p?) Text('About $p pages'),
            ],
          ),
        ),
      ],
    );
  }
}

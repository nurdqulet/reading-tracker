import 'package:flutter/material.dart';

import '../book.dart';
import 'book_cover.dart';

class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: BookCover(url: book.coverUrl, width: 40),
    title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      [book.authorLine, ?book.firstPublishYear?.toString()].join(' · '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    onTap: onTap,
  );
}

import 'package:flutter/material.dart';

import '../book.dart';
import '../../shelf/reading_status.dart';
import 'book_card.dart';
import 'book_tile.dart';

/// A list on a phone, a grid from 600 px: decided by the space we are
/// given (LayoutBuilder), not by the screen size.
class BooksGridOrList extends StatelessWidget {
  const BooksGridOrList({
    super.key,
    required this.books,
    required this.onOpen,
    required this.onNearEnd,
    this.shelf = const {},
  });

  final List<Book> books;

  /// Book id → status, for the books that are on my shelf.
  final Map<String, ReadingStatus> shelf;
  final ValueChanged<Book> onOpen;

  /// Fired while scrolling when less than a screen is left below.
  final VoidCallback onNearEnd;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 500) onNearEnd();
    return false; // let the RefreshIndicator see it too
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: LayoutBuilder(builder: _build),
      );

  Widget _build(BuildContext context, BoxConstraints constraints) {
    if (constraints.maxWidth >= 600) {
      return GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          childAspectRatio: 0.62,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: books.length,
        itemBuilder: (_, i) => BookCard(
          book: books[i],
          onShelf: shelf[books[i].id],
          onTap: () => onOpen(books[i]),
        ),
      );
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: books.length,
      itemBuilder: (_, i) => BookTile(
        book: books[i],
        onShelf: shelf[books[i].id],
        onTap: () => onOpen(books[i]),
      ),
    );
  }
}

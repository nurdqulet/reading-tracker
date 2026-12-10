import 'package:flutter/material.dart';

/// A cover from covers.openlibrary.org, or a book icon when there is none
/// (or no network — the fakes have no covers).
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.url, this.width = 48});

  final Uri? url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: width * 1.5,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.menu_book),
    );
    final u = url;
    if (u == null) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Image.network(
        u.toString(),
        width: width,
        height: width * 1.5,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}

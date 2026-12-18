import 'book.dart';

/// A list of books and where it came from.
class BooksResult {
  const BooksResult(this.items, {this.savedAt, this.hasMore = false});

  final List<Book> items;

  /// Set only when the list came from the offline cache.
  final DateTime? savedAt;

  /// The server has another page after this one.
  final bool hasMore;

  bool get fromCache => savedAt != null;
}

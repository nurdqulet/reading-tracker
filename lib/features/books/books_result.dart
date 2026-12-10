import 'book.dart';

/// A list of books and where it came from.
class BooksResult {
  const BooksResult(this.items, {this.savedAt});

  final List<Book> items;

  /// Set only when the list came from the offline cache.
  final DateTime? savedAt;

  bool get fromCache => savedAt != null;
}

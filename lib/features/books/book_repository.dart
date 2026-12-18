import 'book_detail.dart';
import 'books_result.dart';

/// What the app needs from the catalogue. Http… and Fake… both implement it.
abstract interface class BookRepository {
  /// Search through the API's own query: [query] text, [subject] filter,
  /// [page] from 1 — the API cuts the list into pages, we ask for the next.
  Future<BooksResult> search({
    String query = '',
    String? subject,
    int page = 1,
  });

  Future<BookDetail> getById(String id);
}

import 'book_detail.dart';
import 'books_result.dart';

/// What the app needs from the catalogue. Http… and Fake… both implement it.
abstract interface class BookRepository {
  /// Search through the API's own query: [query] text, [subject] filter.
  Future<BooksResult> search({String query = '', String? subject});

  Future<BookDetail> getById(String id);
}

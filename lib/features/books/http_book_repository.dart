import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_read.dart';
import 'book.dart';
import 'book_detail.dart';
import 'book_repository.dart';
import 'books_cache.dart';
import 'books_result.dart';

/// Open Library over HTTPS. Read-only.
class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this._cache, {required this.host});

  final ApiClient _api;
  final BooksCache _cache;
  final String host;

  static const _fields =
      'key,title,author_name,first_publish_year,cover_i,number_of_pages_median';

  /// Books per page. Small enough to be quick, big enough to fill a screen.
  static const pageSize = 20;

  @override
  Future<BooksResult> search({
    String query = '',
    String? subject,
    int page = 1,
  }) async {
    final uri = Uri.https(host, '/search.json', {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      'subject': ?subject,
      // Open Library needs at least one of q / subject
      if (query.trim().isEmpty && subject == null) 'q': 'subject:fiction',
      'fields': _fields,
      'limit': '$pageSize',
      'page': '$page',
    });
    try {
      final http.Response r = await _api.get(uri);
      final (books, total) = _parse('books', () {
        final body = _api.decode(r) as Map<String, dynamic>;
        final books = [
          for (final doc in body['docs'] as List<dynamic>)
            Book.fromJson(doc as Map<String, dynamic>),
        ];
        // numFound: how many books match in total, on every page.
        return (books, body.intOrNull('numFound') ?? books.length);
      });
      if (page == 1) await _cache.save(books); // the cache keeps page one
      return BooksResult(books, hasMore: page * pageSize < total);
    } on NoConnectionException {
      // A next page offline is an error: the list keeps what it has.
      if (page > 1) rethrow;
      // Offline: the last good list, flagged; no cache → the honest error.
      final cached = await _cache.load();
      if (cached == null) rethrow;
      return cached;
    }
  }

  @override
  Future<BookDetail> getById(String id) async {
    final r = await _api.get(Uri.https(host, '/works/$id.json'));
    return _parse(
      'book $id',
      () => BookDetail.fromJson(_api.decode(r) as Map<String, dynamic>),
    );
  }

  /// A cast that fails while reading is the server's fault, not ours:
  /// BadResponse naming the resource and (from JsonRead) the field.
  T _parse<T>(String resource, T Function() read) {
    try {
      return read();
    } on FormatException catch (e) {
      throw BadResponseException('$resource: ${e.message}');
    } on TypeError catch (e) {
      throw BadResponseException('$resource: $e');
    }
  }
}

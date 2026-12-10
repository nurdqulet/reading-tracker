import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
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

  @override
  Future<BooksResult> search({String query = '', String? subject}) async {
    final uri = Uri.https(host, '/search.json', {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      'subject': ?subject,
      // Open Library needs at least one of q / subject
      if (query.trim().isEmpty && subject == null) 'q': 'subject:fiction',
      'fields': _fields,
      'limit': '30',
    });
    try {
      final http.Response r = await _api.get(uri);
      final books = _parse('books', () {
        final body = _api.decode(r) as Map<String, dynamic>;
        return [
          for (final doc in body['docs'] as List<dynamic>)
            Book.fromJson(doc as Map<String, dynamic>),
        ];
      });
      await _cache.save(books);
      return BooksResult(books);
    } on NoConnectionException {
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

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/books_cache.dart';
import 'package:reading_tracker/features/books/http_book_repository.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('books'));
  tearDown(() => dir.delete(recursive: true));

  HttpBookRepository repo(MockClientHandler h) => HttpBookRepository(
    ApiClient(FakeSecureStore(), client: MockClient(h)),
    BooksCache(dir: () async => dir),
    host: 'openlibrary.org',
  );

  const good =
      '{"docs":[{"key":"/works/OL1W","title":"Dune","author_name":["F. H."]}]}';

  test('search sends q and subject to the API', () async {
    late Uri seen;
    final r = repo((req) async {
      seen = req.url;
      return http.Response(good, 200);
    });
    final result = await r.search(query: 'dune', subject: 'fantasy');
    expect(seen.queryParameters['q'], 'dune');
    expect(seen.queryParameters['subject'], 'fantasy');
    expect(result.items.single.title, 'Dune');
    expect(result.fromCache, isFalse);
  });

  test('a wrong type is BadResponse naming the resource and field', () {
    final r = repo(
      (_) async =>
          http.Response('{"docs":[{"key":"/works/OL1W","title":7}]}', 200),
    );
    expect(
      r.search(query: 'x'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(contains('books'), contains('title')),
        ),
      ),
    );
  });

  test('offline returns the last good list, flagged with its time', () async {
    var online = true;
    final r = repo((_) async {
      if (!online) throw const SocketException('offline');
      return http.Response(good, 200);
    });
    await r.search(query: 'dune'); // fills the cache
    online = false;
    final result = await r.search(query: 'dune');
    expect(result.fromCache, isTrue);
    expect(result.items.single.title, 'Dune');
  });

  test('offline with no cache is the honest NoConnection', () {
    final r = repo((_) async => throw const SocketException('offline'));
    expect(r.search(), throwsA(isA<NoConnectionException>()));
  });

  test('page goes to the API; numFound says if there is more', () async {
    late Uri seen;
    final r = repo((req) async {
      seen = req.url;
      return http.Response(
        '{"numFound":45,"docs":[{"key":"/works/OL1W","title":"Dune"}]}',
        200,
      );
    });
    final second = await r.search(query: 'dune', page: 2); // books 21..40
    expect(seen.queryParameters['page'], '2');
    expect(seen.queryParameters['limit'], '20');
    expect(second.hasMore, isTrue);
    final third = await r.search(query: 'dune', page: 3); // 41..45
    expect(third.hasMore, isFalse);
  });
}

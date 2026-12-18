import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/books/books_model.dart';

import '../../fakes/fake_book_repository.dart';

void main() {
  test('load fills items and clears loading', () async {
    final m = BooksModel(FakeBookRepository());
    await m.load();
    expect(m.items, hasLength(FakeBookRepository.books.length));
    expect(m.loading, isFalse);
    expect(m.error, isNull);
  });

  test('NoConnection without a cache becomes the error state', () async {
    final m = BooksModel(FakeBookRepository(fail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.items, isEmpty);
    expect(m.loading, isFalse);
  });

  test('search goes to the repository with the query', () async {
    final m = BooksModel(FakeBookRepository());
    await m.search('orwell');
    expect(m.items.single.title, 'Nineteen Eighty-Four');
  });

  test('a late answer for an older search is ignored', () async {
    final repo = FakeBookRepository(delay: const Duration(milliseconds: 30));
    final m = BooksModel(repo);
    final first = m.search('dune');
    final second = m.search('orwell'); // newer, wins
    await Future.wait([first, second]);
    expect(m.query, 'orwell');
    expect(m.items.single.title, 'Nineteen Eighty-Four');
  });

  test('typing waits for a pause: three keystrokes, one request', () async {
    final repo = FakeBookRepository();
    final m = BooksModel(repo, debounce: const Duration(milliseconds: 20));
    m.typed('o');
    m.typed('or');
    m.typed('orwell');
    expect(repo.calls, 0); // nothing sent while typing
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(repo.calls, 1);
    expect(m.items.single.title, 'Nineteen Eighty-Four');
    m.dispose();
  });

  test('loadMore adds the next page until there is none', () async {
    final repo = FakeBookRepository(pageSize: 2); // 5 books: 2 + 2 + 1
    final m = BooksModel(repo);
    await m.load();
    expect(m.items, hasLength(2));
    expect(m.hasMore, isTrue);
    await m.loadMore();
    await m.loadMore();
    expect(m.items.map((b) => b.title), [
      for (final b in FakeBookRepository.books) b.title,
    ]);
    expect(m.hasMore, isFalse);
    await m.loadMore(); // nothing left: no request
    expect(repo.calls, 3);
  });

  test('a failed next page keeps the list and shows its own error', () async {
    final repo = FakeBookRepository(pageSize: 2);
    final m = BooksModel(repo);
    await m.load();
    repo.fail = true;
    await m.loadMore();
    expect(m.items, hasLength(2)); // what we had stays
    expect(m.error, isNull); // not the full-screen error
    expect(m.moreError, isA<NoConnectionException>());
    repo.fail = false;
    await m.loadMore(); // Retry
    expect(m.items, hasLength(4));
    expect(m.moreError, isNull);
  });
}

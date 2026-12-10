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
}

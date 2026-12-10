import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/books/book.dart';
import 'package:reading_tracker/features/books/book_detail.dart';

void main() {
  final valid = <String, dynamic>{
    'key': '/works/OL893414W',
    'title': 'Dune',
    'author_name': ['Frank Herbert'],
    'first_publish_year': 1965,
    'cover_i': 11481354,
    'number_of_pages_median': 604.0, // a double where an int is expected
  };

  test('Book.fromJson reads a search result; numbers come as num', () {
    final b = Book.fromJson(valid);
    expect(b.id, 'OL893414W');
    expect(b.authorLine, 'Frank Herbert');
    expect(b.pages, 604);
    expect(b.coverUrl.toString(), contains('11481354-M.jpg'));
  });

  test('Book.fromJson with a wrong type throws, naming the field', () {
    expect(
      () => Book.fromJson({...valid, 'title': 42}),
      throwsA(
        isA<FormatException>().having((e) => e.message, 'm', contains('title')),
      ),
    );
  });

  test('Book toJson / fromJson round-trip', () {
    final b = Book.fromJson(valid);
    final again = Book.fromJson(b.toJson());
    expect(again.toJson(), b.toJson());
  });

  test('missing optional fields are null, not a crash', () {
    final b = Book.fromJson({'key': '/works/OL1W', 'title': 'X'});
    expect(b.authors, isEmpty);
    expect(b.coverUrl, isNull);
    expect(b.authorLine, 'Unknown author');
  });

  test('BookDetail reads the nested description, links and created', () {
    final d = BookDetail.fromJson({
      'key': '/works/OL893414W',
      'title': 'Dune',
      'description': {'type': '/type/text', 'value': 'Arrakis.'},
      'links': [
        {
          'title': 'Review',
          'url': 'https://example.org',
          'type': {'key': '/type/link'},
        },
      ],
      'covers': [1, 2],
      'created': {'type': '/type/datetime', 'value': '2009-12-09T06:52:50'},
    });
    expect(d.description, 'Arrakis.');
    expect(d.links.single.url, 'https://example.org');
    expect(d.created, DateTime(2009, 12, 9, 6, 52, 50));
  });

  test('BookDetail accepts the description as a plain string too', () {
    final d = BookDetail.fromJson({
      'key': '/works/OL1W',
      'title': 'X',
      'description': 'Plain.',
    });
    expect(d.description, 'Plain.');
  });
}

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_detail.dart';
import 'book_link.dart';
import 'book_repository.dart';
import 'books_result.dart';

/// A deterministic catalogue: no network, the same books every time.
/// [fail] makes every call throw NoConnection — the offline demo and tests.
class FakeBookRepository implements BookRepository {
  FakeBookRepository({this.fail = false, this.delay = Duration.zero});

  bool fail;
  final Duration delay;
  int calls = 0;

  static const books = [
    Book(
      id: 'OL893414W',
      title: 'Dune',
      authors: ['Frank Herbert'],
      firstPublishYear: 1965,
      pages: 604,
    ),
    Book(
      id: 'OL27448W',
      title: 'The Lord of the Rings',
      authors: ['J.R.R. Tolkien'],
      firstPublishYear: 1954,
      pages: 1193,
    ),
    Book(
      id: 'OL1168083W',
      title: 'Nineteen Eighty-Four',
      authors: ['George Orwell'],
      firstPublishYear: 1949,
      pages: 328,
    ),
    Book(
      id: 'OL82563W',
      title: "Harry Potter and the Philosopher's Stone",
      authors: ['J. K. Rowling'],
      firstPublishYear: 1997,
      pages: 223,
    ),
    Book(
      id: 'OL15936512W',
      title: 'Abai Zholy',
      authors: ['Mukhtar Auezov'],
      firstPublishYear: 1942,
      pages: 1200,
    ),
  ];

  Future<void> _wait() async {
    calls++;
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<BooksResult> search({String query = '', String? subject}) async {
    await _wait();
    final q = query.trim().toLowerCase();
    return BooksResult([
      for (final b in books)
        if (q.isEmpty ||
            b.title.toLowerCase().contains(q) ||
            b.authorLine.toLowerCase().contains(q))
          b,
    ]);
  }

  @override
  Future<BookDetail> getById(String id) async {
    await _wait();
    final book = books.where((b) => b.id == id).firstOrNull;
    if (book == null) throw const NotFoundException();
    return BookDetail(
      id: book.id,
      title: book.title,
      description: 'A demo description of "${book.title}" — no network used.',
      subjects: const ['Fiction', 'Classics', 'Demo'],
      links: [
        BookLink(title: 'Open Library page', url: book.webUrl.toString()),
      ],
    );
  }
}

import '../../core/api/json_read.dart';

/// One book in the catalogue: a "work" from Open Library's search.
class Book {
  const Book({
    required this.id,
    required this.title,
    this.authors = const [],
    this.firstPublishYear,
    this.coverId,
    this.pages,
  });

  /// "OL893414W" — the key without the "/works/" prefix.
  final String id;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int? pages;

  /// One search result: {"key": "/works/OL893414W", "title": ..., ...}
  factory Book.fromJson(Map<String, dynamic> j) => Book(
    id: j.str('key').replaceFirst('/works/', ''),
    title: j.str('title'),
    authors: j.listOf<String>('author_name'),
    firstPublishYear: j.intOrNull('first_publish_year'),
    coverId: j.intOrNull('cover_i'),
    pages: j.intOrNull('number_of_pages_median'),
  );

  /// The same shape the API sends, so a cached list reads back the same way.
  Map<String, dynamic> toJson() => {
    'key': '/works/$id',
    'title': title,
    'author_name': authors,
    'first_publish_year': firstPublishYear,
    'cover_i': coverId,
    'number_of_pages_median': pages,
  };

  Book copyWith({String? title, List<String>? authors, int? pages}) => Book(
    id: id,
    title: title ?? this.title,
    authors: authors ?? this.authors,
    firstPublishYear: firstPublishYear,
    coverId: coverId,
    pages: pages ?? this.pages,
  );

  // Derived values live here, not in build().
  String get authorLine =>
      authors.isEmpty ? 'Unknown author' : authors.join(', ');

  Uri? get coverUrl => coverId == null
      ? null
      : Uri.https('covers.openlibrary.org', '/b/id/$coverId-M.jpg');

  Uri get webUrl => Uri.https('openlibrary.org', '/works/$id');
}

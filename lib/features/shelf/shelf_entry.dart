import '../../core/api/json_read.dart';
import 'reading_status.dart';

/// One book on the user's shelf: our own resource, full CRUD on MockAPI.
class ShelfEntry {
  const ShelfEntry({
    this.id,
    required this.bookId,
    required this.title,
    required this.author,
    this.coverId,
    this.status = ReadingStatus.wantToRead,
    this.pagesRead = 0,
    this.totalPages = 0,
    this.rating,
    this.review,
    this.startedAt,
    this.finishedAt,
  });

  /// null until the server has created it (the server picks ids).
  final String? id;
  final String bookId;
  final String title;
  final String author;
  final int? coverId;
  final ReadingStatus status;
  final int pagesRead;
  final int totalPages;
  final int? rating; // 1..5
  final String? review;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  factory ShelfEntry.fromJson(Map<String, dynamic> j) => ShelfEntry(
    id: j.str('id'),
    bookId: j.str('bookId'),
    title: j.str('title'),
    author: j.str('author'),
    coverId: j.intOrNull('coverId'),
    status: ReadingStatus.fromWire(j.str('status')),
    pagesRead: j.intOrNull('pagesRead') ?? 0,
    totalPages: j.intOrNull('totalPages') ?? 0,
    rating: j.intOrNull('rating'),
    review: j.strOrNull('review'),
    startedAt: j.dateOrNull('startedAt'),
    finishedAt: j.dateOrNull('finishedAt'),
  );

  /// Without the id: on POST the server chooses it, on PUT it is in the URL.
  Map<String, dynamic> toJson() => {
    'bookId': bookId,
    'title': title,
    'author': author,
    'coverId': coverId,
    'status': status.wire,
    'pagesRead': pagesRead,
    'totalPages': totalPages,
    'rating': rating,
    'review': review,
    'startedAt': startedAt?.toIso8601String(),
    'finishedAt': finishedAt?.toIso8601String(),
  };

  ShelfEntry copyWith({
    String? id,
    ReadingStatus? status,
    int? pagesRead,
    int? totalPages,
    int? Function()? rating,
    String? Function()? review,
    DateTime? Function()? startedAt,
    DateTime? Function()? finishedAt,
    String? title,
    String? author,
  }) => ShelfEntry(
    id: id ?? this.id,
    bookId: bookId,
    title: title ?? this.title,
    author: author ?? this.author,
    coverId: coverId,
    status: status ?? this.status,
    pagesRead: pagesRead ?? this.pagesRead,
    totalPages: totalPages ?? this.totalPages,
    // a function, so that "set it to null" differs from "leave it"
    rating: rating != null ? rating() : this.rating,
    review: review != null ? review() : this.review,
    startedAt: startedAt != null ? startedAt() : this.startedAt,
    finishedAt: finishedAt != null ? finishedAt() : this.finishedAt,
  );

  // Derived values: computed here once, never in build().

  /// 0.0 … 1.0; a book marked Read is finished whatever the pages say.
  double get progress {
    if (status == ReadingStatus.read) return 1;
    if (totalPages <= 0) return 0;
    return (pagesRead / totalPages).clamp(0, 1).toDouble();
  }

  String get progressLabel => totalPages > 0
      ? '$pagesRead / $totalPages pages · ${(progress * 100).round()} %'
      : status.label;

  Uri? get coverUrl => coverId == null
      ? null
      : Uri.https('covers.openlibrary.org', '/b/id/$coverId-M.jpg');
}

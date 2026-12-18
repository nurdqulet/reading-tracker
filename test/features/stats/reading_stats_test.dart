import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/stats/reading_stats.dart';

ShelfEntry _e(
  ReadingStatus status, {
  int read = 0,
  int total = 0,
  int? rating,
  DateTime? finished,
}) => ShelfEntry(
  bookId: 'b',
  title: 't',
  author: 'a',
  status: status,
  pagesRead: read,
  totalPages: total,
  rating: rating,
  finishedAt: finished,
);

void main() {
  test('counts per status, pages and this year', () {
    final s = ReadingStats.of([
      _e(ReadingStatus.read, read: 10, total: 300, finished: DateTime(2026)),
      _e(ReadingStatus.read, total: 200, finished: DateTime(2025)),
      _e(ReadingStatus.reading, read: 50, total: 400),
      _e(ReadingStatus.wantToRead),
    ], year: 2026);
    expect(s.total, 4);
    expect(s.byStatus[ReadingStatus.read], 2);
    expect(s.byStatus[ReadingStatus.reading], 1);
    expect(s.byStatus[ReadingStatus.wantToRead], 1);
    expect(s.pagesRead, 300 + 200 + 50); // a Read book counts in full
    expect(s.finishedThisYear, 1);
    expect(s.readShare, 0.5);
  });

  test('average rating skips unrated books; none rated is null, not 0', () {
    final some = ReadingStats.of([
      _e(ReadingStatus.read, rating: 5),
      _e(ReadingStatus.read, rating: 4),
      _e(ReadingStatus.reading),
    ], year: 2026);
    expect(some.averageRating, 4.5);

    final none = ReadingStats.of([_e(ReadingStatus.reading)], year: 2026);
    expect(none.averageRating, isNull);
  });

  test('an empty shelf is all zeros, no division by zero', () {
    final s = ReadingStats.of(const [], year: 2026);
    expect(s.total, 0);
    expect(s.readShare, 0);
    expect(s.pagesRead, 0);
  });
}

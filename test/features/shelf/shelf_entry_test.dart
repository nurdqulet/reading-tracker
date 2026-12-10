import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

void main() {
  final valid = <String, dynamic>{
    'id': '7',
    'bookId': 'OL893414W',
    'title': 'Dune',
    'author': 'Frank Herbert',
    'coverId': null,
    'status': 'reading',
    'pagesRead': 151,
    'totalPages': 604.0,
    'rating': null,
    'review': null,
    'startedAt': '2026-11-20T00:00:00.000',
    'finishedAt': null,
  };

  test('fromJson reads every field; nullable JSON is null in Dart', () {
    final e = ShelfEntry.fromJson(valid);
    expect(e.id, '7');
    expect(e.status, ReadingStatus.reading);
    expect(e.totalPages, 604);
    expect(e.rating, isNull);
    expect(e.startedAt, DateTime(2026, 11, 20));
  });

  test('fromJson with a wrong type names the field', () {
    expect(
      () => ShelfEntry.fromJson({...valid, 'pagesRead': '151'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'm',
          contains('pagesRead'),
        ),
      ),
    );
  });

  test('toJson / fromJson round-trip (id comes from the server)', () {
    final e = ShelfEntry.fromJson(valid);
    final again = ShelfEntry.fromJson({...e.toJson(), 'id': '7'});
    expect(again.toJson(), e.toJson());
  });

  test('progress is derived: pages read / total, Read means 100 %', () {
    final e = ShelfEntry.fromJson(valid);
    expect(e.progress, closeTo(0.25, 0.001));
    expect(e.copyWith(status: ReadingStatus.read).progress, 1);
    expect(e.copyWith(totalPages: 0).progress, 0);
  });
}

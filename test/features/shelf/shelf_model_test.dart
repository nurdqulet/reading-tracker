import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/reading_status.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

import '../../fakes/fake_shelf_repository.dart';

const _draft = ShelfEntry(bookId: 'OL27448W', title: 'LOTR', author: 'Tolkien');

void main() {
  test('load fills the shelf from the server', () async {
    final m = ShelfModel(FakeShelfRepository());
    await m.load();
    expect(m.count, 2);
    expect(m.error, isNull);
  });

  test('NoConnection becomes the error state', () async {
    final m = ShelfModel(FakeShelfRepository(fail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.items, isEmpty);
    expect(m.loading, isFalse);
  });

  test('add keeps the server copy, with the id the server chose', () async {
    final m = ShelfModel(FakeShelfRepository());
    await m.load();
    final saved = await m.add(_draft);
    expect(saved.id, '3');
    expect(m.items.last.id, '3');
  });

  test('a book cannot be added twice', () async {
    final m = ShelfModel(FakeShelfRepository());
    await m.load();
    await m.add(_draft);
    expect(m.add(_draft), throwsA(isA<ValidationException>()));
    expect(m.count, 3);
  });

  test('a failed delete leaves the list as the server has it', () async {
    final repo = FakeShelfRepository();
    final m = ShelfModel(repo);
    await m.load();
    repo.fail = true;
    await expectLater(m.delete('1'), throwsA(isA<NoConnectionException>()));
    expect(m.count, 2);
  });

  test('sorted is a copy: the server order is not mutated', () async {
    final m = ShelfModel(FakeShelfRepository());
    await m.load();
    final before = [for (final e in m.items) e.id];
    expect(m.sorted.first.title, 'Dune');
    expect([for (final e in m.items) e.id], before);
  });

  test('statusByBook: the catalogue id leads to my status', () async {
    final m = ShelfModel(FakeShelfRepository());
    await m.load();
    expect(m.statusByBook['OL893414W'], ReadingStatus.reading); // Dune
    expect(m.statusByBook['OL1168083W'], ReadingStatus.read); // 1984
    expect(m.statusByBook['OL27448W'], isNull); // not on the shelf
  });
}

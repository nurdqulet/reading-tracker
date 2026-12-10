import '../../core/api/api_exception.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

/// An in-memory shelf: deterministic ids ("1", "2", …), no network.
/// [fail] makes every call throw NoConnection.
class FakeShelfRepository implements ShelfRepository {
  FakeShelfRepository({
    this.fail = false,
    this.delay = Duration.zero,
    List<ShelfEntry>? seed,
  }) {
    for (final e in seed ?? _demo) {
      final id = '${_nextId++}';
      _items[id] = e.copyWith(id: id);
    }
  }

  bool fail;
  final Duration delay;
  final _items = <String, ShelfEntry>{};
  var _nextId = 1;

  static final _demo = [
    ShelfEntry(
      bookId: 'OL893414W',
      title: 'Dune',
      author: 'Frank Herbert',
      status: ReadingStatus.reading,
      pagesRead: 240,
      totalPages: 604,
      startedAt: DateTime(2026, 11, 20),
    ),
    const ShelfEntry(
      bookId: 'OL1168083W',
      title: 'Nineteen Eighty-Four',
      author: 'George Orwell',
      status: ReadingStatus.read,
      pagesRead: 328,
      totalPages: 328,
      rating: 5,
      review: 'Still too real.',
    ),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    await _wait();
    return _items.values.toList();
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    await _wait();
    return _items[id] ?? (throw const NotFoundException());
  }

  @override
  Future<ShelfEntry> create(ShelfEntry draft) async {
    await _wait();
    final id = '${_nextId++}';
    return _items[id] = draft.copyWith(id: id);
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    await _wait();
    final id = entry.id;
    if (id == null || !_items.containsKey(id)) throw const NotFoundException();
    return _items[id] = entry;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    if (_items.remove(id) == null) throw const NotFoundException();
  }
}

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../stats/reading_stats.dart';
import 'reading_status.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

/// The user's shelf. The list is always what the server answered:
/// create, update and delete wait for the server and then apply its copy.
class ShelfModel extends ChangeNotifier {
  ShelfModel(this._repo);

  final ShelfRepository _repo;

  List<ShelfEntry> _items = const [];
  bool _loading = false;
  ApiException? _error;

  List<ShelfEntry> get items => _items;
  bool get loading => _loading;
  ApiException? get error => _error;

  /// For the badge on the navigation bar.
  int get count => _items.length;

  /// A sorted copy for the screen; the server's order is never mutated.
  List<ShelfEntry> get sorted =>
      [..._items]..sort((a, b) => a.title.compareTo(b.title));

  bool contains(String bookId) => _items.any((e) => e.bookId == bookId);

  /// The join with the catalogue: Open Library's book id → where I am
  /// with it. The catalogue list looks each of its books up here.
  Map<String, ReadingStatus> get statusByBook => {
    for (final e in _items) e.bookId: e.status,
  };

  /// The numbers for the Stats tab, from the entries the server sent.
  ReadingStats get stats => ReadingStats.of(_items, year: DateTime.now().year);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.getAll();
    } on ApiException catch (e) {
      _error = e;
    }
    _loading = false;
    notifyListeners();
  }

  /// Rule: a book is on the shelf at most once.
  /// Failures are rethrown: the form shows them, the list stays as it was.
  Future<ShelfEntry> add(ShelfEntry draft) async {
    if (contains(draft.bookId)) {
      throw ValidationException('"${draft.title}" is already on your shelf');
    }
    final saved = await _repo.create(draft);
    _items = [..._items, saved];
    notifyListeners();
    return saved;
  }

  Future<ShelfEntry> update(ShelfEntry entry) async {
    final saved = await _repo.update(entry);
    _items = [for (final e in _items) e.id == saved.id ? saved : e];
    notifyListeners();
    return saved;
  }

  Future<void> delete(String id) async {
    await _repo.delete(id); // throws → nothing removed locally
    _items = [
      for (final e in _items)
        if (e.id != id) e,
    ];
    notifyListeners();
  }
}

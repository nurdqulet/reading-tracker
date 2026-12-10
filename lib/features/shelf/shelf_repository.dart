import 'shelf_entry.dart';

/// The user's own collection: full create / read / update / delete.
abstract interface class ShelfRepository {
  Future<List<ShelfEntry>> getAll();
  Future<ShelfEntry> getById(String id);

  /// Returns the server's copy, with the id it chose.
  Future<ShelfEntry> create(ShelfEntry draft);
  Future<ShelfEntry> update(ShelfEntry entry);
  Future<void> delete(String id);
}

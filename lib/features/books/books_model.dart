import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

/// The catalogue list: what to search for and what came back.
/// No BuildContext, no SnackBar, no Navigator — screens decide that.
class BooksModel extends ChangeNotifier {
  BooksModel(this._repo, {this._subject});

  final BookRepository _repo;

  List<Book> _items = const [];
  bool _loading = false;
  ApiException? _error;
  DateTime? _savedAt;
  String _query = '';
  String? _subject;
  int _generation = 0; // which request is the latest one
  bool _disposed = false;

  List<Book> get items => _items;
  bool get loading => _loading;
  ApiException? get error => _error;
  String get query => _query;
  String? get subject => _subject;

  /// Set only when the list came from the offline cache.
  DateTime? get savedAt => _savedAt;

  Future<void> search(String query) {
    _query = query;
    return load();
  }

  Future<void> setSubject(String? subject) {
    _subject = subject;
    return load();
  }

  Future<void> load() async {
    final generation = ++_generation;
    _loading = true;
    _error = null;
    _notify();
    try {
      final result = await _repo.search(query: _query, subject: _subject);
      if (generation != _generation) return; // a newer search won
      _items = result.items;
      _savedAt = result.savedAt;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _error = e;
    }
    _loading = false;
    _notify();
  }

  // An answer that arrives after the screen is gone is ignored.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

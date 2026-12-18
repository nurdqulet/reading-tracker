import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

/// The catalogue list: what to search for and what came back.
/// No BuildContext, no SnackBar, no Navigator — screens decide that.
class BooksModel extends ChangeNotifier {
  BooksModel(
    this._repo, {
    this._subject,
    this.debounce = const Duration(milliseconds: 400),
  });

  final BookRepository _repo;

  /// How long typing must pause before the search goes out.
  final Duration debounce;

  List<Book> _items = const [];
  bool _loading = false;
  ApiException? _error;
  DateTime? _savedAt;
  String _query = '';
  String? _subject;
  int _generation = 0; // which request is the latest one
  bool _disposed = false;
  Timer? _typing;

  // Paging: the last page we have, is there another, is it on its way.
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;
  ApiException? _moreError;

  List<Book> get items => _items;
  bool get loading => _loading;
  ApiException? get error => _error;
  String get query => _query;
  String? get subject => _subject;
  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;

  /// The next page failed: the list stays, a Retry sits under it.
  ApiException? get moreError => _moreError;

  /// Set only when the list came from the offline cache.
  DateTime? get savedAt => _savedAt;

  /// Every keystroke: the search waits for a pause in typing, so
  /// "dune" is one request, not four.
  void typed(String query) {
    _typing?.cancel();
    _typing = Timer(debounce, () => unawaited(search(query)));
  }

  Future<void> search(String query) {
    _typing?.cancel(); // Done on the keyboard: no need to wait
    _query = query;
    return load();
  }

  Future<void> setSubject(String? subject) {
    _subject = subject;
    return load();
  }

  /// Page one, from scratch.
  Future<void> load() async {
    final generation = ++_generation;
    _loading = true;
    _error = null;
    _moreError = null;
    _loadingMore = false;
    _notify();
    try {
      final result = await _repo.search(query: _query, subject: _subject);
      if (generation != _generation) return; // a newer search won
      _items = result.items;
      _savedAt = result.savedAt;
      _hasMore = result.hasMore;
      _page = 1;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _error = e;
    }
    _loading = false;
    _notify();
  }

  /// The next page, added to the end. Called when the list nears its end.
  Future<void> loadMore() async {
    if (!_hasMore || _loading || _loadingMore) return; // one at a time
    final generation = _generation;
    _loadingMore = true;
    _moreError = null;
    _notify();
    try {
      final result = await _repo.search(
        query: _query,
        subject: _subject,
        page: _page + 1,
      );
      if (generation != _generation) return; // the search changed meanwhile
      _items = [..._items, ...result.items]; // a new list, not add()
      _hasMore = result.hasMore;
      _page++;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _moreError = e;
    }
    _loadingMore = false;
    _notify();
  }

  // An answer that arrives after the screen is gone is ignored.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _typing?.cancel();
    super.dispose();
  }
}

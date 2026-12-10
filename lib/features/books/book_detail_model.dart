import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book_detail.dart';
import 'book_repository.dart';

/// One book's details. Lives as long as its screen: created by the
/// screen's provider and disposed when the user goes back.
class BookDetailModel extends ChangeNotifier {
  BookDetailModel(this._repo, this.id);

  final BookRepository _repo;
  final String id;

  BookDetail? _detail;
  bool _loading = false;
  ApiException? _error;
  bool _disposed = false;

  BookDetail? get detail => _detail;
  bool get loading => _loading;
  ApiException? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final d = await _repo.getById(id);
      // Back was pressed while we waited: nobody listens any more, and
      // notifyListeners() on a disposed model would throw. Ignore it.
      if (_disposed) return;
      _detail = d;
    } on ApiException catch (e) {
      if (_disposed) return;
      _error = e;
    }
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

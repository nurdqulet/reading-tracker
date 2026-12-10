import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/json_read.dart';
import 'book.dart';
import 'books_result.dart';

/// The last good list, in Documents (Temporary may be wiped by the OS),
/// written together with the time it was saved.
class BooksCache {
  BooksCache({Future<Directory> Function()? dir})
    : _dir = dir ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _dir;

  Future<File> _file() async => File('${(await _dir()).path}/books.json');

  Future<void> save(List<Book> books, {DateTime? now}) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode({
        'savedAt': (now ?? DateTime.now()).toIso8601String(),
        'items': [for (final b in books) b.toJson()],
      }),
    );
  }

  /// null when there is no cache or it cannot be read.
  Future<BooksResult?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final body = jsonDecode(await file.readAsString());
      if (body is! Map<String, dynamic>) return null;
      return BooksResult([
        for (final j in body.listOf<Map<String, dynamic>>('items'))
          Book.fromJson(j),
      ], savedAt: body.date('savedAt'));
    } on FormatException {
      return null; // a broken cache is no cache
    }
  }
}

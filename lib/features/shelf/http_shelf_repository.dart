import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

/// The shelf on MockAPI.io: GET / POST / PUT / DELETE on {path}[/{id}].
class HttpShelfRepository implements ShelfRepository {
  HttpShelfRepository(this._api, {required this.host, required this.path});

  final ApiClient _api;
  final String host;
  final String path; // "/api/v1/shelf"

  Uri _uri([String? id]) => Uri.https(host, id == null ? path : '$path/$id');

  @override
  Future<List<ShelfEntry>> getAll() async {
    final http.Response r = await _api.get(_uri());
    return _parse('shelf', () {
      final list = _api.decode(r) as List<dynamic>;
      return [
        for (final j in list) ShelfEntry.fromJson(j as Map<String, dynamic>),
      ];
    });
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    final r = await _api.get(_uri(id));
    return _parse('shelf/$id', () => _one(r));
  }

  @override
  Future<ShelfEntry> create(ShelfEntry draft) async {
    final r = await _api.post(_uri(), draft.toJson());
    _expect(r, const {201}, 'create');
    return _parse('shelf (created)', () => _one(r));
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    final id = entry.id;
    if (id == null) throw ArgumentError('update needs an id');
    final r = await _api.put(_uri(id), entry.toJson());
    _expect(r, const {200}, 'update');
    return _parse('shelf/$id', () => _one(r));
  }

  @override
  Future<void> delete(String id) async {
    final r = await _api.delete(_uri(id));
    _expect(r, const {200, 204}, 'delete');
  }

  ShelfEntry _one(http.Response r) =>
      ShelfEntry.fromJson(_api.decode(r) as Map<String, dynamic>);

  // 2xx is not enough: a create that answers 200 did not create anything.
  void _expect(http.Response r, Set<int> codes, String what) {
    if (!codes.contains(r.statusCode)) {
      throw BadResponseException('$what: expected $codes, got ${r.statusCode}');
    }
  }

  T _parse<T>(String resource, T Function() read) {
    try {
      return read();
    } on FormatException catch (e) {
      throw BadResponseException('$resource: ${e.message}');
    } on TypeError catch (e) {
      throw BadResponseException('$resource: $e');
    }
  }
}

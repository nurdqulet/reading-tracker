import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/http_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

import '../../fakes/fake_secure_store.dart';

const _draft = ShelfEntry(bookId: 'OL1W', title: 'Dune', author: 'F. H.');

HttpShelfRepository _repo(MockClientHandler h) => HttpShelfRepository(
  ApiClient(FakeSecureStore(), client: MockClient(h)),
  host: 'x.mockapi.io',
  path: '/api/v1/shelf',
);

void main() {
  test('create POSTs JSON and expects 201 with the new id', () async {
    late http.Request seen;
    final repo = _repo((r) async {
      seen = r;
      return http.Response(jsonEncode({..._draft.toJson(), 'id': '9'}), 201);
    });
    final saved = await repo.create(_draft);
    expect(seen.method, 'POST');
    expect(seen.url.path, '/api/v1/shelf');
    expect(saved.id, '9');
  });

  test('create answered with 200 is a BadResponse, not a success', () {
    final repo = _repo(
      (_) async =>
          http.Response(jsonEncode({..._draft.toJson(), 'id': '9'}), 200),
    );
    expect(repo.create(_draft), throwsA(isA<BadResponseException>()));
  });

  test('delete sends DELETE to /shelf/{id}', () async {
    late http.Request seen;
    final repo = _repo((r) async {
      seen = r;
      return http.Response('{}', 200);
    });
    await repo.delete('4');
    expect(seen.method, 'DELETE');
    expect(seen.url.path, '/api/v1/shelf/4');
  });

  test('a wrong type in the list names shelf and the field', () {
    final repo = _repo(
      (_) async => http.Response(
        jsonEncode([
          {..._draft.toJson(), 'id': '1', 'totalPages': 'many'},
        ]),
        200,
      ),
    );
    expect(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(contains('shelf'), contains('totalPages')),
        ),
      ),
    );
  });
}

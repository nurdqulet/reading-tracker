import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';

import '../../fakes/fake_secure_store.dart';

ApiClient _api(MockClientHandler handler, {String? token}) =>
    ApiClient(FakeSecureStore(token), client: MockClient(handler));

final _uri = Uri.https('example.org', '/things');

void main() {
  test('404 becomes NotFoundException', () {
    final api = _api((_) async => http.Response('', 404));
    expect(api.get(_uri), throwsA(isA<NotFoundException>()));
  });

  test('500 becomes ServerException with the status', () {
    final api = _api((_) async => http.Response('<html>', 500));
    expect(
      api.get(_uri),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });

  test('SocketException becomes NoConnectionException', () {
    final api = _api((_) async => throw const SocketException('offline'));
    expect(api.get(_uri), throwsA(isA<NoConnectionException>()));
  });

  test('400 becomes ValidationException with the server message', () {
    final api = _api(
      (_) async => http.Response('{"message":"Invalid credentials"}', 400),
    );
    expect(
      api.post(_uri, {'a': 1}),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.message,
          'message',
          'Invalid credentials',
        ),
      ),
    );
  });

  test('a server that never answers is NoConnection after the timeout', () {
    final never = Completer<http.Response>(); // never completed
    final api = ApiClient(
      FakeSecureStore(),
      client: MockClient((_) => never.future),
      timeout: const Duration(milliseconds: 50),
    );
    expect(api.get(_uri), throwsA(isA<NoConnectionException>()));
  });

  test('the token goes into Authorization, JSON gets a Content-Type', () async {
    late http.Request seen;
    final api = _api((r) async {
      seen = r;
      return http.Response('{}', 201);
    }, token: 'abc');
    await api.post(_uri, {'title': 'Dune'});
    expect(seen.headers['Authorization'], 'Bearer abc');
    expect(seen.headers['Content-Type'], startsWith('application/json'));
    expect(seen.body, '{"title":"Dune"}');
  });
}

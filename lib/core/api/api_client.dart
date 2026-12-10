import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

/// The only class that talks to the network.
///
/// Every request: the token from secure storage, a 10-second timeout, the
/// status checked before the body. Every failure leaves as [ApiException].
/// [client] is optional so main.dart never imports package:http; tests pass
/// a MockClient here.
class ApiClient {
  ApiClient(
    this._store, {
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final SecureStore _store;
  final Duration timeout;

  Future<http.Response> get(Uri uri) => _send('GET', uri);
  Future<http.Response> post(Uri uri, Object body) =>
      _send('POST', uri, body: body);
  Future<http.Response> put(Uri uri, Object body) =>
      _send('PUT', uri, body: body);
  Future<http.Response> delete(Uri uri) => _send('DELETE', uri);

  /// The body as Dart objects; a body that is not JSON is BadResponse.
  dynamic decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException('not JSON: ${e.message}');
    }
  }

  // The token is added here and nowhere else; no screen ever sees it.
  Future<Map<String, String>> _headers({required bool json}) async => {
    'Accept': 'application/json',
    if (json) 'Content-Type': 'application/json',
    if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Future<http.Response> _send(String method, Uri uri, {Object? body}) async {
    final request = http.Request(method, uri)
      ..headers.addAll(await _headers(json: body != null));
    if (body != null) request.body = jsonEncode(body);

    final watch = Stopwatch()..start();
    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    if (kDebugMode) {
      // method, path, status, time — never the headers (the token is there)
      log(
        '$method ${uri.path} -> ${response.statusCode} '
        '(${watch.elapsedMilliseconds} ms)',
        name: 'api',
      );
    }
    _check(response);
    return response;
  }

  // The status before the body: a 500 page is not JSON.
  void _check(http.Response r) {
    final code = r.statusCode;
    if (code >= 200 && code < 300) return;
    if (code == 401 || code == 403) throw const UnauthorizedException();
    if (code == 404) throw const NotFoundException();
    if (code == 400 || code == 422) throw ValidationException(_message(r));
    if (code >= 500) throw ServerException(code);
    throw BadResponseException('unexpected status $code');
  }

  // The server's own words, if it sent {"message": "..."}.
  String _message(http.Response r) {
    try {
      final body = jsonDecode(r.body);
      if (body case {'message': final String m}) return m;
    } on FormatException {
      // not JSON: fall through to the status
    }
    return 'The server refused the request (${r.statusCode})';
  }
}

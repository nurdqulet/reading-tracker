import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_read.dart';
import 'auth_repository.dart';

/// dummyjson.com: a real POST /auth/login answering with a JWT.
/// A wrong password is a 400 {"message": "Invalid credentials"}.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, {required this.host});

  final ApiClient _api;
  final String host;

  @override
  Future<String> signIn(String username, String password) async {
    final r = await _api.post(Uri.https(host, '/auth/login'), {
      'username': username,
      'password': password,
      'expiresInMins': 60 * 24 * 30,
    });
    try {
      return (_api.decode(r) as Map<String, dynamic>).str('accessToken');
    } on FormatException catch (e) {
      throw BadResponseException('auth: ${e.message}');
    } on TypeError catch (e) {
      throw BadResponseException('auth: $e');
    }
  }
}

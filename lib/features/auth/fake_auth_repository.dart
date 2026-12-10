import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

/// Offline sign-in for the defence build: the dummyjson demo user works,
/// anything else is refused the way the real server refuses it.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;

  @override
  Future<String> signIn(String username, String password) async {
    await Future<void>.delayed(delay);
    if (username == 'emilys' && password == 'emilyspass') return 'fake-jwt';
    throw const ValidationException('Invalid credentials');
  }
}

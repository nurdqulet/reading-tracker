/// Sign-in: credentials in, a token out.
abstract interface class AuthRepository {
  Future<String> signIn(String username, String password);
}

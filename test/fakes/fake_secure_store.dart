import 'package:reading_tracker/core/storage/secure_store.dart';

/// Secure storage in memory: no Keystore in a unit test.
class FakeSecureStore implements SecureStore {
  FakeSecureStore([this.token]);

  String? token;

  @override
  Future<void> saveToken(String t) async => token = t;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}

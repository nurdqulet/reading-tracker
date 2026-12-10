import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/auth/auth_model.dart';
import 'package:reading_tracker/features/auth/fake_auth_repository.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  test('sign in puts the token into secure storage', () async {
    final store = FakeSecureStore();
    final m = AuthModel(FakeAuthRepository(delay: Duration.zero), store);
    await m.signIn('emilys', 'emilyspass');
    expect(m.signedIn, isTrue);
    expect(store.token, 'fake-jwt');
  });

  test('wrong password: the server error, still signed out', () async {
    final store = FakeSecureStore();
    final m = AuthModel(FakeAuthRepository(delay: Duration.zero), store);
    await expectLater(
      m.signIn('emilys', 'nope123'),
      throwsA(isA<ValidationException>()),
    );
    expect(m.signedIn, isFalse);
    expect(store.token, isNull);
  });

  test('sign out deletes the token', () async {
    final store = FakeSecureStore('t');
    final m = AuthModel(FakeAuthRepository(), store, token: 't');
    await m.signOut();
    expect(m.signedIn, isFalse);
    expect(store.token, isNull);
  });
}

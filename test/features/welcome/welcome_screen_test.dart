import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/app.dart';
import 'package:reading_tracker/core/storage/prefs_keys.dart';
import 'package:reading_tracker/features/auth/auth_model.dart';
import 'package:reading_tracker/features/auth/fake_auth_repository.dart';
import 'package:reading_tracker/features/settings/settings_model.dart';

import '../../fakes/fake_prefs.dart';
import '../../fakes/fake_secure_store.dart';

void main() {
  testWidgets('first launch: welcome, Get started saves the flag, then login', (
    tester,
  ) async {
    final prefs = FakePrefs();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(prefs, dark: false, onboarded: false),
          ),
          ChangeNotifierProvider(
            create: (_) => AuthModel(FakeAuthRepository(), FakeSecureStore()),
          ),
        ],
        child: const App(signedIn: false, onboarded: false),
      ),
    );

    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(prefs.values[PrefsKeys.onboarded], true); // not shown again
    expect(find.text('Get started'), findsNothing);
    expect(find.text('Sign in'), findsWidgets); // the login screen
  });
}

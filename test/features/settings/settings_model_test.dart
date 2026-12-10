import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/storage/prefs_keys.dart';
import 'package:reading_tracker/features/settings/settings_model.dart';

import '../../fakes/fake_prefs.dart';

void main() {
  test('dark mode is written to shared_preferences', () async {
    final prefs = FakePrefs();
    final m = SettingsModel(prefs, dark: false);
    await m.setDark(true);
    expect(m.dark, isTrue);
    expect(prefs.values[PrefsKeys.dark], true);
  });

  test('clearing the default subject removes the key', () async {
    final prefs = FakePrefs()..values[PrefsKeys.defaultSubject] = 'fantasy';
    final m = SettingsModel(prefs, dark: false, defaultSubject: 'fantasy');
    await m.setDefaultSubject(null);
    expect(m.defaultSubject, isNull);
    expect(prefs.values.containsKey(PrefsKeys.defaultSubject), isFalse);
  });
}

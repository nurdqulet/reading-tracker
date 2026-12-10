import 'package:shared_preferences/shared_preferences.dart';

/// shared_preferences in a map: no platform channel, no disk.
class FakePrefs implements SharedPreferencesAsync {
  final values = <String, Object>{};

  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

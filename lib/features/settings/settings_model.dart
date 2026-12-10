import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/prefs_keys.dart';

/// Settings that survive a restart. The first values are read in main()
/// before runApp, so the first frame already has the right theme.
class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this._dark,
    this._defaultSubject,
    this._photoPath,
    this._devShelfHost,
  });

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _defaultSubject;
  String? _photoPath;
  String? _devShelfHost;

  bool get dark => _dark;
  String? get defaultSubject => _defaultSubject;

  /// A file in Documents, never in the temporary directory.
  String? get photoPath => _photoPath;

  /// Debug builds only: a shelf host picked by a tester (next start).
  String? get devShelfHost => _devShelfHost;

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners(); // the screen does not wait for the disk
    await _prefs.setBool(PrefsKeys.dark, v);
  }

  Future<void> setDefaultSubject(String? s) =>
      _setString(PrefsKeys.defaultSubject, s, () => _defaultSubject = s);

  Future<void> setPhotoPath(String? p) =>
      _setString(PrefsKeys.photoPath, p, () => _photoPath = p);

  Future<void> setDevShelfHost(String? h) =>
      _setString(PrefsKeys.devShelfHost, h, () => _devShelfHost = h);

  Future<void> _setString(String key, String? v, VoidCallback apply) async {
    apply();
    notifyListeners();
    if (v == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, v);
    }
  }
}

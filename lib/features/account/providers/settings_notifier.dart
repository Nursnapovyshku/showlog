import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/storage_keys.dart';
import '../../watchlist/models/watch_status.dart';

/// User settings backed by shared_preferences (R20). The prefs instance is
/// loaded before runApp, so the first frame already has the right theme.
class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._prefs)
    : _darkMode = _prefs.getBool(StorageKeys.darkMode) ?? false,
      _defaultFilter = WatchStatus.tryParse(
        _prefs.getString(StorageKeys.defaultFilter),
      ),
      _photoPath = _prefs.getString(StorageKeys.photoPath);

  final SharedPreferences _prefs;
  bool _darkMode;
  WatchStatus? _defaultFilter;
  String? _photoPath;

  bool get darkMode => _darkMode;
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  /// The watchlist filter at start-up; null = all statuses.
  WatchStatus? get defaultFilter => _defaultFilter;

  /// A file in the application documents directory (R32).
  String? get photoPath => _photoPath;

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _prefs.setBool(StorageKeys.darkMode, value);
  }

  Future<void> setDefaultFilter(WatchStatus? value) async {
    _defaultFilter = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove(StorageKeys.defaultFilter);
    } else {
      await _prefs.setString(StorageKeys.defaultFilter, value.json);
    }
  }

  Future<void> setPhotoPath(String path) async {
    _photoPath = path;
    notifyListeners();
    await _prefs.setString(StorageKeys.photoPath, path);
  }
}

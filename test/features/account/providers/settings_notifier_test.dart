import 'package:showlog/features/account/providers/settings_notifier.dart';
import 'package:showlog/features/watchlist/models/watch_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('settings survive a restart (a new notifier reads them back)', () async {
    SharedPreferences.setMockInitialValues({});
    final first = SettingsNotifier(await SharedPreferences.getInstance());
    expect(first.themeMode, ThemeMode.light);
    await first.setDarkMode(true);
    await first.setDefaultFilter(WatchStatus.watching);
    await first.setPhotoPath('/docs/profile.jpg');

    final restarted = SettingsNotifier(await SharedPreferences.getInstance());
    expect(restarted.themeMode, ThemeMode.dark);
    expect(restarted.defaultFilter, WatchStatus.watching);
    expect(restarted.photoPath, '/docs/profile.jpg');
  });

  test('"All" filter removes the stored value', () async {
    SharedPreferences.setMockInitialValues({'default_filter': 'completed'});
    final settings = SettingsNotifier(await SharedPreferences.getInstance());
    expect(settings.defaultFilter, WatchStatus.completed);
    await settings.setDefaultFilter(null);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('default_filter'), isNull);
  });
}

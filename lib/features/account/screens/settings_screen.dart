import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../watchlist/models/watch_status.dart';
import '../../watchlist/providers/watchlist_notifier.dart';
import '../providers/account_notifier.dart';
import '../providers/settings_notifier.dart';
import 'profile_photo_tile.dart';

/// Screen 6: profile photo, dark mode, default filter, About, sign out.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Sign out?',
      message: 'You will need to log in again.',
      confirmLabel: 'Sign out',
    );
    if (!confirmed || !context.mounted) return;
    await context.read<AccountNotifier>().signOut(); // the gate shows Login
  }

  void _setFilter(BuildContext context, WatchStatus? value) {
    unawaited(context.read<SettingsNotifier>().setDefaultFilter(value));
    context.read<WatchlistNotifier>().setFilter(value);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ProfilePhotoTile(),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: (v) =>
                unawaited(context.read<SettingsNotifier>().setDarkMode(v)),
          ),
          ListTile(
            leading: const Icon(Icons.filter_list),
            title: const Text('Default watchlist filter'),
            subtitle: DropdownButton<WatchStatus?>(
              value: settings.defaultFilter,
              isExpanded: true,
              onChanged: (v) => _setFilter(context, v),
              items: [
                const DropdownMenuItem(value: null, child: Text('All')),
                for (final s in WatchStatus.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About ShowLog'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => unawaited(_signOut(context)),
          ),
        ],
      ),
    );
  }
}

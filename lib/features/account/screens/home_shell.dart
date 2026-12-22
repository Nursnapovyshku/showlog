import 'package:flutter/material.dart';

import '../../catalogue/screens/catalogue_screen.dart';
import '../../watchlist/screens/watchlist_screen.dart';
import 'settings_screen.dart';
import 'watchlist_nav_icon.dart';

/// The signed-in app: Shows · Watchlist · Settings.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const CatalogueScreen(),
          WatchlistScreen(onBrowse: () => setState(() => _index = 0)),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Shows'),
          NavigationDestination(
            icon: WatchlistNavIcon(),
            selectedIcon: WatchlistNavIcon(selected: true),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

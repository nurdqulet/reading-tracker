import 'package:flutter/material.dart';

import '../books/books_screen.dart';
import '../settings/settings_screen.dart';
import '../stats/stats_screen.dart';
import '../shelf/shelf_screen.dart';
import 'shelf_badge_icon.dart';

/// Four tabs. IndexedStack keeps each tab's scroll and search alive.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  void _go(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const BooksScreen(),
          ShelfScreen(onFindBooks: () => _go(0)),
          StatsScreen(onFindBooks: () => _go(0)),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Find'),
          NavigationDestination(
            icon: ShelfBadgeIcon(selected: false),
            selectedIcon: ShelfBadgeIcon(selected: true),
            label: 'My shelf',
          ),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Stats'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

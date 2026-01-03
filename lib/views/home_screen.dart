import 'package:flutter/material.dart';
import 'package:focus_flow/models/session_model.dart';
import 'package:focus_flow/ui/colors.dart';
import 'package:focus_flow/views/settings_screen.dart';
import 'package:focus_flow/views/sessions_screen.dart';

import 'activities_screen.dart';
import 'dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  final ThemeMode initialThemeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  const HomeScreen({super.key, required this.initialThemeMode, required this.onThemeModeChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Pages order: Dashboard, Activities (2nd tab), Summary, Settings
    final pages = [
      const DashboardScreen(),
      const ActivitiesScreen(),
      const SessionsScreen(),
      SettingsScreen(initialThemeMode: widget.initialThemeMode, onThemeModeChanged: widget.onThemeModeChanged),
    ];

    final titles = ['Dashboard', 'Activities', 'Sessions', 'Settings'];

    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? 'Focus Flow' : titles[_index]),
        actions: [
          IconButton(
            icon: Icon(widget.initialThemeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode),
            onPressed: () {
              final next = widget.initialThemeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
              widget.onThemeModeChanged(next);
            },
          )
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: Builder(
        builder: (context) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final navColor = isDark ? kOnPrimary : kTextPrimary;
          return BottomNavigationBar(
            currentIndex: _index,
            onTap: (i) => setState(() => _index = i),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: navColor,
            unselectedItemColor: navColor.withOpacity(0.65),
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Activities'),
              BottomNavigationBarItem(icon: Icon(Icons.play_circle_fill), label: 'Sessions'),
              BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
            ],
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../path/path_screen.dart';
import '../ide/ide_screen.dart';
import '../ranks/ranks_screen.dart';
import '../profile/profile_screen.dart';

/// Hosts the four bottom-nav tabs. Tab switching is local UI state (not
/// a go_router branch) — simplest thing that matches the UI/UX concept's
/// tab bar without adding StatefulShellRoute complexity for an MVP.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _tabs = [
    PathScreen(),
    IdeScreen(),
    RanksScreen(),
    ProfileScreen(),
  ];

  static const _labels = ['Path', 'IDE', 'Ranks', 'Profile'];
  static const _icons = [
    Icons.route_rounded,
    Icons.terminal_rounded,
    Icons.emoji_events_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final p = DevlyPalette.dark;
    return Theme(
      data: buildDevlyTheme(p, Brightness.dark),
      child: Scaffold(
        backgroundColor: p.bg,
        body: IndexedStack(index: _index, children: _tabs),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: [
            for (var i = 0; i < _labels.length; i++)
              BottomNavigationBarItem(
                icon: Icon(_icons[i]),
                label: _labels[i].toUpperCase(),
              ),
          ],
        ),
      ),
    );
  }
}

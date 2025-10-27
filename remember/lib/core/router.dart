import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remember/features/home/home_page.dart';
import 'package:remember/features/daily/train_plan_page.dart';
import 'package:remember/features/games/simon/simon_page.dart';
import 'package:remember/features/games/match/match_page.dart';
import 'package:remember/features/games/nback/nback_page.dart';
import 'package:remember/features/stats/stats_page.dart';
import 'package:remember/features/settings/settings_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => RootScaffold(
        currentLocation: state.uri.toString(),
        child: child,
      ),
      routes: [
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: '/train',
          name: 'train',
          builder: (context, state) => const TrainPlanPage(),
          routes: [
            GoRoute(
              path: 'simon',
              name: 'simon',
              builder: (context, state) => const SimonPage(),
            ),
            GoRoute(
              path: 'match',
              name: 'match',
              builder: (context, state) => const MatchPage(),
            ),
            GoRoute(
              path: 'nback',
              name: 'nback',
              builder: (context, state) => const NBackPage(),
            ),
          ],
        ),
        GoRoute(
          path: '/stats',
          name: 'stats',
          builder: (context, state) => const StatsPage(),
        ),
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) => const SettingsPage(),
        ),
      ],
    ),
  ],
);

class RootScaffold extends StatelessWidget {
  final String currentLocation;
  final Widget child;
  const RootScaffold({super.key, required this.currentLocation, required this.child});

  int _indexForLocation(String location) {
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/train')) return 1;
    if (location.startsWith('/stats')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }

  String _titleForIndex(int index) {
    switch (index) {
      case 0:
        return '首页';
      case 1:
        return '训练';
      case 2:
        return '统计';
      case 3:
        return '设置';
      default:
        return '记忆力训练';
    }
  }

  void _goForIndex(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/train');
        break;
      case 2:
        context.go('/stats');
        break;
      case 3:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = currentLocation;
    final currentIndex = _indexForLocation(location);
    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForIndex(currentIndex)),
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (idx) => _goForIndex(context, idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '首页'),
          NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: '训练'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: '统计'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: '设置'),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const _tabs = ['/home', '/history', '/languages', '/settings'];

  int _indexFor(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    final i = _tabs.indexWhere((t) => loc.startsWith(t));
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _indexFor(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => context.go(_tabs[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.translate_rounded), label: 'Translate'),
          NavigationDestination(icon: Icon(Icons.history_rounded),   label: 'History'),
          NavigationDestination(icon: Icon(Icons.language_rounded),  label: 'Languages'),
          NavigationDestination(icon: Icon(Icons.settings_rounded),  label: 'Settings'),
        ],
      ),
    );
  }
}

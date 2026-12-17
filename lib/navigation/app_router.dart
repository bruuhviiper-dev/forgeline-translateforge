import 'package:go_router/go_router.dart';
import '../core/common/app_state.dart';
import '../screens/home/home_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/languages/languages_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/paywall/paywall_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../shared/main_shell.dart';

class AppRouter {
  static GoRouter build(AppState appState) {
    return GoRouter(
      initialLocation: '/home',
      redirect: (ctx, state) {
        if (!appState.onboardingDone &&
            !state.matchedLocation.startsWith('/onboarding')) {
          return '/onboarding';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const OnboardingScreen(),
        ),
        ShellRoute(
          builder: (_, _, child) => MainShell(child: child),
          routes: [
            GoRoute(path: '/home',      builder: (_, _) => const HomeScreen()),
            GoRoute(path: '/history',   builder: (_, _) => const HistoryScreen()),
            GoRoute(path: '/languages', builder: (_, _) => const LanguagesScreen()),
            GoRoute(path: '/settings',  builder: (_, _) => const SettingsScreen()),
          ],
        ),
        GoRoute(
          path: '/paywall',
          builder: (_, _) => const PaywallScreen(),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/watchlist/presentation/watchlist_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/coin_details/presentation/coin_details_screen.dart';
import '../../features/watchlist/presentation/add_coin_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/scanner/presentation/scanner_screen.dart';
import '../../features/alerts/presentation/alerts_screen.dart';
import '../theme/app_theme.dart';
import '../constants/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_provider.dart';

/// A Listenable adapter so GoRouter can react to auth changes
/// without being fully recreated (which resets initialLocation).
class _AuthNotifierListenable extends ChangeNotifier {
  _AuthNotifierListenable(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, __) {
      notifyListeners();
    });
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authListenable = _AuthNotifierListenable(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authListenable,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final currentLocation = state.matchedLocation;

      final isAuthRoute = currentLocation == '/auth' ||
          currentLocation == '/splash' ||
          currentLocation == '/onboarding';

      // While auth is still loading (checking secure storage), don't redirect
      if (authState.isLoading) {
        return null;
      }

      // If user is authenticated and on an auth screen, send them home
      if (authState.isAuthenticated && isAuthRoute) {
        return '/';
      }

      // If user is NOT authenticated and NOT on an auth screen, send to auth
      if (!authState.isAuthenticated && !isAuthRoute) {
        return '/auth';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (_, __) => const AuthScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => _AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const WatchlistScreen()),
          GoRoute(path: '/scanner', builder: (_, __) => const ScannerScreen()),
          GoRoute(path: '/alerts', builder: (_, __) => const AlertsScreen()),
          GoRoute(
              path: '/settings', builder: (_, __) => const SettingsScreen()),
        ],
      ),
      GoRoute(
        path: '/coin/:symbol',
        builder: (context, state) {
          final symbol = state.pathParameters['symbol']!;
          return CoinDetailsScreen(symbol: symbol);
        },
      ),
      GoRoute(
        path: '/add-coin',
        builder: (_, __) => const AddCoinScreen(),
      ),
    ],
  );
});

class _AppShell extends StatefulWidget {
  final Widget child;
  const _AppShell({required this.child});

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _fabController;
  late Animation<double> _fabScale;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _fabScale = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody:
          true, // Crucial for floating nav bar so content scrolls behind it
      body: widget.child,
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 64,
          margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          decoration: BoxDecoration(
            color: context.surface
                .withValues(alpha: 0.95), // Smooth semi-transparent look
            borderRadius: BorderRadius.circular(32), // Round floating shape
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(
              color: context.border.withValues(alpha: 0.6),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.visibility_outlined, Icons.visibility,
                    'Watchlist'),
                _buildNavItem(1, Icons.radar_outlined, Icons.radar, 'Scanner'),
                _buildFab(context), // Center embedded floating action button
                _buildNavItem(3, Icons.notifications_outlined,
                    Icons.notifications, 'Alerts'),
                _buildNavItem(4, Icons.person_outline, Icons.person, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFab(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push('/add-coin');
      },
      child: ScaleTransition(
        scale: _fabScale,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.yellow,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.yellow.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Icon(
            Icons.add,
            color: context.isDarkMode ? const Color(0xFF1E2329) : Colors.white,
            size: 26,
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
      int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppColors.yellow : context.text2;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _currentIndex = index);
          if (index == 0) context.go('/');
          if (index == 1) context.go('/scanner');
          if (index == 3) context.go('/alerts');
          if (index == 4) context.go('/settings');
        },
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                isSelected ? activeIcon : icon,
                color: color,
                size: 22,
                key: ValueKey(isSelected),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

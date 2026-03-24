import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/records/records_screen.dart';
import '../screens/records/add_record_screen.dart';
import '../screens/records/record_detail_screen.dart';
import '../screens/budget/budget_screen.dart';
import '../screens/documents/documents_screen.dart';
import '../screens/ai/ai_assistant_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../models/record_model.dart';

// ── Route Names ────────────────────────────────────────
abstract class AppRoutes {
  static const splash        = '/';
  static const login         = '/login';
  static const register      = '/register';
  static const dashboard     = '/dashboard';
  static const records       = '/records';
  static const addRecord     = '/records/add';
  static const recordDetail  = '/records/:id';
  static const budget        = '/budget';
  static const documents     = '/documents';
  static const aiAssistant   = '/ai-assistant';
  static const notifications = '/notifications';
  static const settings      = '/settings';
}

// ── Router Provider ────────────────────────────────────
final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final isLoggedIn = auth.value != null;
      final isAuth     = state.matchedLocation == AppRoutes.login ||
                         state.matchedLocation == AppRoutes.register;
      final isSplash   = state.matchedLocation == AppRoutes.splash;

      if (isSplash) return null;
      if (!isLoggedIn && !isAuth) return AppRoutes.login;
      if (isLoggedIn  &&  isAuth) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.records,
            builder: (_, __) => const RecordsScreen(),
          ),
          GoRoute(
            path: AppRoutes.budget,
            builder: (_, __) => const BudgetScreen(),
          ),
          GoRoute(
            path: AppRoutes.documents,
            builder: (_, __) => const DocumentsScreen(),
          ),
          GoRoute(
            path: AppRoutes.aiAssistant,
            builder: (_, __) => const AIAssistantScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.addRecord,
        builder: (_, __) => const AddRecordScreen(),
      ),
      GoRoute(
        path: AppRoutes.recordDetail,
        builder: (context, state) {
          final record = state.extra as RecordModel?;
          return RecordDetailScreen(record: record);
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});

// ── Bottom Navigation Shell ────────────────────────────
class _MainShell extends ConsumerWidget {
  const _MainShell({required this.child});

  final Widget child;

  static const _tabs = [
    AppRoutes.dashboard,
    AppRoutes.records,
    AppRoutes.budget,
    AppRoutes.documents,
    AppRoutes.aiAssistant,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final idx      = _tabs.indexOf(location).clamp(0, _tabs.length - 1);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => context.go(_tabs[i]),
        destinations: const [
          NavigationDestination(
            icon:          Icon(Icons.dashboard_outlined),
            selectedIcon:  Icon(Icons.dashboard),
            label:         'Home',
          ),
          NavigationDestination(
            icon:          Icon(Icons.receipt_long_outlined),
            selectedIcon:  Icon(Icons.receipt_long),
            label:         'Records',
          ),
          NavigationDestination(
            icon:          Icon(Icons.account_balance_wallet_outlined),
            selectedIcon:  Icon(Icons.account_balance_wallet),
            label:         'Budget',
          ),
          NavigationDestination(
            icon:          Icon(Icons.folder_outlined),
            selectedIcon:  Icon(Icons.folder),
            label:         'Docs',
          ),
          NavigationDestination(
            icon:          Icon(Icons.auto_awesome_outlined),
            selectedIcon:  Icon(Icons.auto_awesome),
            label:         'AI',
          ),
        ],
      ),
    );
  }
}

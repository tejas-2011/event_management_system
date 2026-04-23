import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../core/widgets/chart_screen.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/auth/presentation/screens/dashboard_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/reports/presentation/screens/reports_screen.dart';
import '../features/auth/presentation/screens/shell_screen.dart';
import '../features/maintenance/presentation/screens/add_membership_screen.dart';
import '../features/maintenance/presentation/screens/maintenance_menu_screen.dart';
import '../features/maintenance/presentation/screens/update_membership_screen.dart';
import '../features/transactions/presentation/screens/transactions_screen.dart';

class AppRouter {
  static GoRouter router(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: AppRoutes.login,
      refreshListenable: _AuthChangeNotifier(authBloc),
      redirect: _redirect(authBloc),
      routes: [
        // ── Public ──────────────────────────────────────────────
        GoRoute(
          path: AppRoutes.login,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: LoginScreen(),
          ),
        ),

        // ── Authenticated shell ──────────────────────────────────
        ShellRoute(
          pageBuilder: (context, state, child) => NoTransitionPage(
            child: ShellScreen(child: child),
          ),
          routes: [
            // Dashboard
            GoRoute(
              path: AppRoutes.dashboard,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: DashboardScreen(),
              ),
            ),

            // ── Maintenance (parent) with children nested ────────
            GoRoute(
              path: AppRoutes.maintenance,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: MaintenanceMenuScreen(),
              ),
              routes: [
                // /maintenance/add-membership
                GoRoute(
                  path: 'add-membership',
                  pageBuilder: (context, state) => MaterialPage(
                    key: state.pageKey,
                    child: const AddMembershipScreen(),
                  ),
                ),
                // /maintenance/update-membership
                GoRoute(
                  path: 'update-membership',
                  pageBuilder: (context, state) => MaterialPage(
                    key: state.pageKey,
                    child: const UpdateMembershipScreen(),
                  ),
                ),
              ],
            ),

            // Reports
            GoRoute(
              path: AppRoutes.reports,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ReportsScreen(),
              ),
            ),

            // Transactions
            GoRoute(
              path: AppRoutes.transactions,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: TransactionsScreen(),
              ),
            ),

            // Chart
            GoRoute(
              path: AppRoutes.chart,
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ChartScreen(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static GoRouterRedirect _redirect(AuthBloc authBloc) {
    return (context, state) {
      final authState = authBloc.state;
      final loc = state.matchedLocation;
      final onLogin = loc == AppRoutes.login;

      if (authState is AuthInitial || authState is AuthLoading) {
        return onLogin ? null : AppRoutes.login;
      }

      if (authState is AuthUnauthenticated || authState is AuthFailure) {
        return onLogin ? null : AppRoutes.login;
      }

      if (authState is AuthAuthenticated) {
        if (onLogin) return AppRoutes.dashboard;

        if (!authState.user.isAdmin &&
            loc.startsWith(AppRoutes.maintenance)) {
          return AppRoutes.dashboard;
        }
      }

      return null;
    };
  }
}

class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(AuthBloc bloc) {
    bloc.stream.listen((_) => notifyListeners());
  }
}
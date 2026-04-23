import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

class ShellScreen extends StatelessWidget {
  final Widget child;

  const ShellScreen({super.key, required this.child});

  int _locationToIndex(String location, bool isAdmin) {
    if (location.startsWith(AppRoutes.maintenance)) return isAdmin ? 1 : 0;
    if (location.startsWith(AppRoutes.reports)) return isAdmin ? 2 : 1;
    if (location.startsWith(AppRoutes.transactions)) return isAdmin ? 3 : 2;
    if (location.startsWith(AppRoutes.chart)) return isAdmin ? 4 : 3;
    return 0; // dashboard
  }

  void _onTabTap(BuildContext context, int index, bool isAdmin) {
    if (isAdmin) {
      switch (index) {
        case 0: context.go(AppRoutes.dashboard); break;
        case 1: context.go(AppRoutes.maintenance); break;
        case 2: context.go(AppRoutes.reports); break;
        case 3: context.go(AppRoutes.transactions); break;
        case 4: context.go(AppRoutes.chart); break;
      }
    } else {
      switch (index) {
        case 0: context.go(AppRoutes.dashboard); break;
        case 1: context.go(AppRoutes.reports); break;
        case 2: context.go(AppRoutes.transactions); break;
        case 3: context.go(AppRoutes.chart); break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isAdmin =
            state is AuthAuthenticated && state.user.isAdmin;
        final location = GoRouterState.of(context).matchedLocation;
        final currentIndex = _locationToIndex(location, isAdmin);

        final adminTabs = [
          _navItem(Icons.home_rounded, Icons.home_outlined, 'Home'),
          _navItem(Icons.build_circle_rounded,
              Icons.build_circle_outlined, 'Maintain'),
          _navItem(Icons.bar_chart_rounded,
              Icons.bar_chart_outlined, 'Reports'),
          _navItem(Icons.receipt_long_rounded,
              Icons.receipt_long_outlined, 'Trans.'),
          _navItem(Icons.show_chart_rounded,
              Icons.show_chart_rounded, 'Chart'),
        ];

        final userTabs = [
          _navItem(Icons.home_rounded, Icons.home_outlined, 'Home'),
          _navItem(Icons.bar_chart_rounded,
              Icons.bar_chart_outlined, 'Reports'),
          _navItem(Icons.receipt_long_rounded,
              Icons.receipt_long_outlined, 'Trans.'),
          _navItem(Icons.show_chart_rounded,
              Icons.show_chart_rounded, 'Chart'),
        ];

        final tabs = isAdmin ? adminTabs : userTabs;

        return Scaffold(
          backgroundColor: const Color(0xFF0D0D1A),
          body: child,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0F0E1E),
              border: Border(
                top: BorderSide(
                  color: Colors.white.withOpacity(0.08),
                  width: 0.5,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: NavigationBar(
              backgroundColor: Colors.transparent,
              indicatorColor: const Color(0xFFD4AF37).withOpacity(0.15),
              selectedIndex: currentIndex,
              elevation: 0,
              height: 68,
              labelBehavior:
              NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (i) =>
                  _onTabTap(context, i, isAdmin),
              destinations: tabs
                  .asMap()
                  .entries
                  .map(
                    (e) => NavigationDestination(
                  icon: Icon(
                    e.value.outlinedIcon,
                    color: Colors.white38,
                    size: 22,
                  ),
                  selectedIcon: Icon(
                    e.value.filledIcon,
                    color: const Color(0xFFD4AF37),
                    size: 22,
                  ),
                  label: e.value.label,
                ),
              )
                  .toList(),
            ),
          ),
        );
      },
    );
  }

  _NavItem _navItem(
      IconData filled, IconData outlined, String label) =>
      _NavItem(
          filledIcon: filled, outlinedIcon: outlined, label: label);
}

class _NavItem {
  final IconData filledIcon;
  final IconData outlinedIcon;
  final String label;
  _NavItem(
      {required this.filledIcon,
        required this.outlinedIcon,
        required this.label});
}
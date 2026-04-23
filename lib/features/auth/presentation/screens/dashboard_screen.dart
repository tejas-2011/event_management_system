import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_routes.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../features/auth/domain/entities/user_entity.dart';
import '../../../../features/maintenance/presentation/bloc/membership_bloc.dart';
import '../../../../features/maintenance/presentation/bloc/membership_event.dart';
import '../../../../features/maintenance/presentation/bloc/membership_state.dart';
import '../../../../features/maintenance/domain/entities/membership_entity.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MembershipBloc>().add(const LoadMemberships());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        final isAdmin = user?.isAdmin ?? false;

        return Scaffold(
          backgroundColor: const Color(0xFF0D0D1A),
          body: CustomScrollView(
            slivers: [
              _buildAppBar(context, user, isAdmin),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildWelcomeBanner(user),
                    const SizedBox(height: 28),
                    _buildSectionLabel('Membership Overview'),
                    const SizedBox(height: 14),
                    _buildStatsRow(),
                    const SizedBox(height: 28),
                    _buildSectionLabel('Quick Access'),
                    const SizedBox(height: 14),
                    _buildMenuGrid(context, isAdmin),
                    const SizedBox(height: 28),
                    if (isAdmin) ...[
                      _buildSectionLabel('Maintenance'),
                      const SizedBox(height: 14),
                      _buildMaintenanceCards(context),
                      const SizedBox(height: 28),
                    ],
                    _buildSectionLabel('Session Info'),
                    const SizedBox(height: 14),
                    _buildInfoCard(user),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Live Stats Row ────────────────────────────────────────────
  Widget _buildStatsRow() {
    return BlocBuilder<MembershipBloc, MembershipState>(
      builder: (context, state) {
        final all = switch (state) {
          MembershipsLoaded s => s.memberships,
          _ => <MembershipEntity>[],
        };

        final now = DateTime.now();
        final total = all.length;
        final active = all
            .where((m) =>
        m.status == MembershipStatus.active &&
            m.expiryDate.isAfter(now))
            .length;
        final expired = all
            .where((m) =>
        m.status == MembershipStatus.active &&
            m.expiryDate.isBefore(now))
            .length;
        final inactive =
            all.where((m) => m.status == MembershipStatus.inactive).length;

        return Row(
          children: [
            _statCard('Total', total, const Color(0xFFD4AF37),
                Icons.people_outline_rounded),
            const SizedBox(width: 10),
            _statCard('Active', active, const Color(0xFF4CAF50),
                Icons.check_circle_outline_rounded),
            const SizedBox(width: 10),
            _statCard('Expired', expired, const Color(0xFFFF6B6B),
                Icons.timer_off_outlined),
            const SizedBox(width: 10),
            _statCard('Inactive', inactive, const Color(0xFF9E9BB8),
                Icons.block_outlined),
          ],
        );
      },
    );
  }

  Widget _statCard(String label, int count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Color(0xFF9E9BB8), fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  // ── App Bar ───────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context, UserEntity? user, bool isAdmin) {
    return SliverAppBar(
      expandedHeight: 100,
      pinned: true,
      backgroundColor: const Color(0xFF0D0D1A),
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Row(
          children: [
            const Icon(Icons.event_note_rounded,
                color: Color(0xFFD4AF37), size: 20),
            const SizedBox(width: 8),
            const Text(
              'EMS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isAdmin
                    ? const Color(0xFFD4AF37).withOpacity(0.2)
                    : Colors.indigo.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isAdmin
                      ? const Color(0xFFD4AF37).withOpacity(0.5)
                      : Colors.indigo.withOpacity(0.5),
                ),
              ),
              child: Text(
                isAdmin ? 'ADMIN' : 'USER',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: isAdmin
                      ? const Color(0xFFD4AF37)
                      : Colors.indigo.shade200,
                ),
              ),
            ),
          ],
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A1040), Color(0xFF0D0D1A)],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: Colors.white60),
          tooltip: 'Logout',
          onPressed: () => _confirmLogout(context),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1A1040),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        title: const Text('Sign Out',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: Colors.white60),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<AuthBloc>().add(LogoutRequested());
            },
            child: const Text('Sign Out',
                style: TextStyle(color: Color(0xFFD4AF37))),
          ),
        ],
      ),
    );
  }

  // ── Welcome Banner ────────────────────────────────────────────
  Widget _buildWelcomeBanner(UserEntity? user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A2060), Color(0xFF1A1040)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFD4AF37), Color(0xFFB8960C)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD4AF37).withOpacity(0.4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Center(
              child: Text(
                user?.username.substring(0, 1).toUpperCase() ?? 'U',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1040),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${user?.username ?? 'User'}!',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.isAdmin == true
                      ? 'Full system access granted'
                      : 'Reports & Transactions access',
                  style: const TextStyle(fontSize: 13, color: Colors.white54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFFD4AF37),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white60,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  // ── Menu Grid ─────────────────────────────────────────────────
  Widget _buildMenuGrid(BuildContext context, bool isAdmin) {
    final items = [
      if (isAdmin)
        _MenuCard(
          icon: Icons.build_circle_outlined,
          label: 'Maintenance',
          subtitle: 'Manage records',
          color: const Color(0xFFD4AF37),
          bgColor: const Color(0xFF2A2010),
          borderColor: const Color(0xFFD4AF37),
          onTap: () => context.go(AppRoutes.maintenance),
        ),
      _MenuCard(
        icon: Icons.bar_chart_rounded,
        label: 'Reports',
        subtitle: 'View analytics',
        color: const Color(0xFF60A5FA),
        bgColor: const Color(0xFF101828),
        borderColor: const Color(0xFF1E3A5F),
        onTap: () => context.go(AppRoutes.reports),
      ),
      _MenuCard(
        icon: Icons.receipt_long_rounded,
        label: 'Transactions',
        subtitle: 'Track payments',
        color: const Color(0xFF34D399),
        bgColor: const Color(0xFF0A1F18),
        borderColor: const Color(0xFF134E33),
        onTap: () => context.go(AppRoutes.transactions),
      ),
      _MenuCard(
        icon: Icons.show_chart_rounded,
        label: 'Chart',
        subtitle: 'Visual overview',
        color: const Color(0xFFA78BFA),
        bgColor: const Color(0xFF150D2A),
        borderColor: const Color(0xFF3B1F6B),
        onTap: () => context.go(AppRoutes.chart),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: items.map((item) => _buildMenuTile(item)).toList(),
    );
  }

  Widget _buildMenuTile(_MenuCard item) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: item.bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: item.borderColor.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, color: item.color, size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: item.color.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Maintenance Cards ─────────────────────────────────────────
  Widget _buildMaintenanceCards(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            icon: Icons.person_add_alt_1_rounded,
            label: 'Add Membership',
            color: const Color(0xFFD4AF37),
            onTap: () => context.go(AppRoutes.addMembership),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            icon: Icons.manage_accounts_rounded,
            label: 'Update Membership',
            color: const Color(0xFFF97316),
            onTap: () => context.go(AppRoutes.updateMembership),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Info Card ─────────────────────────────────────────────────
  Widget _buildInfoCard(UserEntity? user) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          _buildInfoRow(Icons.person_outline, 'Username',
              user?.username ?? '-'),
          const Divider(color: Colors.white12, height: 20),
          _buildInfoRow(Icons.shield_outlined, 'Role',
              user?.role.name.toUpperCase() ?? '-'),
          const Divider(color: Colors.white12, height: 20),
          _buildInfoRow(
              Icons.check_circle_outline, 'Status', 'Active Session'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white38),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(fontSize: 13, color: Colors.white38)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                fontSize: 13,
                color: Colors.white70,
                fontWeight: FontWeight.w500)),
      ],
    );
  }
}

// ── Menu Card Data Class ──────────────────────────────────────────────────────
class _MenuCard {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback onTap;

  _MenuCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.bgColor,
    required this.borderColor,
    required this.onTap,
  });
}
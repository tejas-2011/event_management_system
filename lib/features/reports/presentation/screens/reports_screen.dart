import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_bloc.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_event.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_state.dart';

// ── Filter enum ───────────────────────────────────────────────────────────────
enum _Filter { all, active, inactive, expired }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}


class _ReportsScreenState extends State<ReportsScreen> {
  // ── Theme tokens ──────────────────────────────────────────────
  static const _bg = Color(0xFF0D0D1A);
  static const _surface = Color(0xFF1A1040);
  static const _gold = Color(0xFFD4AF37);
  static const _goldLight = Color(0xFFF0D060);
  static const _textPrimary = Color(0xFFF0EEF8);
  static const _textSecondary = Color(0xFF9E9BB8);
  static const _inputFill = Color(0xFF12102A);
  static const _success = Color(0xFF4CAF50);
  static const _error = Color(0xFFFF6B6B);

  _Filter _activeFilter = _Filter.all;

  @override
  void initState() {
    super.initState();
    context.read<MembershipBloc>().add(const LoadMemberships());
  }


  // ── Filtering logic ───────────────────────────────────────────
  List<MembershipEntity> _applyFilter(List<MembershipEntity> all) {

    final now = DateTime.now();
    switch (_activeFilter) {
      case _Filter.all:
        return all;
      case _Filter.active:
        return all
            .where((m) =>
        m.status == MembershipStatus.active &&
            m.expiryDate.isAfter(now))
            .toList();
      case _Filter.inactive:
        return all
            .where((m) => m.status == MembershipStatus.inactive)
            .toList();
      case _Filter.expired:
        return all
            .where((m) =>
        m.status == MembershipStatus.active &&
            m.expiryDate.isBefore(now))
            .toList();
    }
  }

  // ── Summary counts ────────────────────────────────────────────
  Map<String, int> _summarise(List<MembershipEntity> all) {
    final now = DateTime.now();
    return {
      'total': all.length,
      'active': all
          .where((m) =>
      m.status == MembershipStatus.active &&
          m.expiryDate.isAfter(now))
          .length,
      'inactive':
      all.where((m) => m.status == MembershipStatus.inactive).length,
      'expired': all
          .where((m) =>
      m.status == MembershipStatus.active &&
          m.expiryDate.isBefore(now))
          .length,
    };
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/'
          '${d.year}';

  // ── BUILD ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Reports',
          style: TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          // Refresh button
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: _gold, size: 22),
            onPressed: () =>
                context.read<MembershipBloc>().add(const LoadMemberships()),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _gold.withOpacity(0.3)),
        ),
      ),
      body: BlocBuilder<MembershipBloc, MembershipState>(
        builder: (context, state) {
          if (state is MembershipLoading || state is MembershipInitial) {
            return const Center(
              child: CircularProgressIndicator(color: _gold),
            );
          }

          if (state is MembershipError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded,
                      color: _error, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style:
                    const TextStyle(color: _textSecondary, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => context
                        .read<MembershipBloc>()
                        .add(const LoadMemberships()),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: _bg,
                    ),
                  ),
                ],
              ),
            );
          }

          // Covers MembershipsLoaded + post-add/update states
          final allMemberships = switch (state) {
            MembershipsLoaded s => s.memberships,
            MembershipAdded _ => _lastLoaded,
            MembershipUpdated _ => _lastLoaded,
            _ => _lastLoaded,
          };

          // Cache for after add/update events
          if (state is MembershipsLoaded) {
            _lastLoaded = state.memberships;
          }

          final summary = _summarise(allMemberships);
          final filtered = _applyFilter(allMemberships);

          return RefreshIndicator(
            color: _gold,
            backgroundColor: _surface,
            onRefresh: () async {
              context
                  .read<MembershipBloc>()
                  .add(const LoadMemberships());
            },
            child: CustomScrollView(
              slivers: [
                // ── Summary Cards ──────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                    child: _summaryRow(summary),
                  ),
                ),

                // ── Filter Chips ───────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: _filterChips(),
                  ),
                ),

                // ── Result count ───────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Text(
                      '${filtered.length} record${filtered.length == 1 ? '' : 's'} found',
                      style: const TextStyle(
                          color: _textSecondary, fontSize: 12),
                    ),
                  ),
                ),

                // ── List or Empty ──────────────────────────────
                filtered.isEmpty
                    ? SliverFillRemaining(
                  child: _emptyState(),
                )
                    : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (ctx, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _membershipCard(filtered[i]),
                      ),
                      childCount: filtered.length,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<MembershipEntity> _lastLoaded = [];

  // ── Summary Row ───────────────────────────────────────────────
  Widget _summaryRow(Map<String, int> s) {
    return Row(
      children: [
        _summaryCard('Total', s['total']!, _gold, Icons.people_outline_rounded),
        const SizedBox(width: 10),
        _summaryCard(
            'Active', s['active']!, _success, Icons.check_circle_outline),
        const SizedBox(width: 10),
        _summaryCard('Inactive', s['inactive']!, _textSecondary,
            Icons.block_outlined),
        const SizedBox(width: 10),
        _summaryCard(
            'Expired', s['expired']!, _error, Icons.timer_off_outlined),
      ],
    );
  }

  Widget _summaryCard(
      String label, int count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style:
              const TextStyle(color: _textSecondary, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  // ── Filter Chips ──────────────────────────────────────────────
  Widget _filterChips() {
    final filters = [
      (_Filter.all, 'All'),
      (_Filter.active, 'Active'),
      (_Filter.inactive, 'Inactive'),
      (_Filter.expired, 'Expired'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = _activeFilter == f.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _activeFilter = f.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? _gold.withOpacity(0.15)
                      : _inputFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? _gold.withOpacity(0.7)
                        : _textSecondary.withOpacity(0.3),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  f.$2,
                  style: TextStyle(
                    color: isSelected ? _goldLight : _textSecondary,
                    fontSize: 13,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Membership Card ───────────────────────────────────────────
  Widget _membershipCard(MembershipEntity m) {
    final now = DateTime.now();
    final isExpired =
        m.status == MembershipStatus.active && m.expiryDate.isBefore(now);
    final isInactive = m.status == MembershipStatus.inactive;

    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    if (isInactive) {
      statusColor = _textSecondary;
      statusLabel = 'Inactive';
      statusIcon = Icons.block_outlined;
    } else if (isExpired) {
      statusColor = _error;
      statusLabel = 'Expired';
      statusIcon = Icons.timer_off_outlined;
    } else {
      statusColor = _success;
      statusLabel = 'Active';
      statusIcon = Icons.check_circle_outline;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header — name + status badge
          Row(
            children: [
              Expanded(
                child: Text(
                  m.memberName,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border:
                  Border.all(color: statusColor.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 11),
                    const SizedBox(width: 4),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: _textSecondary.withOpacity(0.12), height: 1),
          const SizedBox(height: 10),

          // Details grid
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardDetail(Icons.badge_outlined, m.membershipNumber),
                    const SizedBox(height: 6),
                    _cardDetail(Icons.email_outlined, m.email),
                    const SizedBox(height: 6),
                    _cardDetail(Icons.phone_outlined, m.phone),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardDetail(
                        Icons.calendar_today_outlined,
                        'Start: ${_formatDate(m.startDate)}'),
                    const SizedBox(height: 6),
                    _cardDetail(
                      Icons.event_busy_outlined,
                      'Expiry: ${_formatDate(m.expiryDate)}',
                      valueColor:
                      isExpired ? _error : _goldLight,
                    ),
                    const SizedBox(height: 6),
                    _cardDetail(
                        Icons.timer_outlined, m.durationLabel),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cardDetail(IconData icon, String value,
      {Color? valueColor}) {
    return Row(
      children: [
        Icon(icon, color: _textSecondary, size: 13),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: valueColor ?? _textPrimary,
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ── Empty State ───────────────────────────────────────────────
  Widget _emptyState() {
    final isFiltered = _activeFilter != _Filter.all;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isFiltered
                ? Icons.filter_list_off_rounded
                : Icons.people_outline_rounded,
            color: _textSecondary.withOpacity(0.4),
            size: 56,
          ),
          const SizedBox(height: 16),
          Text(
            isFiltered
                ? 'No ${_activeFilter.name} memberships'
                : 'No memberships yet',
            style: const TextStyle(
              color: _textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isFiltered
                ? 'Try a different filter'
                : 'Add members from the Maintenance menu',
            style: TextStyle(
              color: _textSecondary.withOpacity(0.6),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
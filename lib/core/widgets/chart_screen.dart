import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_bloc.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_event.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_state.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen>
    with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFF0D0D1A);
  static const _surface = Color(0xFF1A1040);
  static const _gold = Color(0xFFD4AF37);
  static const _goldLight = Color(0xFFF0D060);
  static const _textPrimary = Color(0xFFF0EEF8);
  static const _textSecondary = Color(0xFF9E9BB8);
  static const _success = Color(0xFF4CAF50);
  static const _error = Color(0xFFFF6B6B);

  late AnimationController _animCtrl;
  late Animation<double> _barAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _barAnim = CurvedAnimation(
      parent: _animCtrl,
      curve: Curves.easeOutCubic,
    );
    context.read<MembershipBloc>().add(const LoadMemberships());
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Membership Chart',
          style: TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon:
            const Icon(Icons.refresh_rounded, color: _gold, size: 22),
            onPressed: () {
              context
                  .read<MembershipBloc>()
                  .add(const LoadMemberships());
              _animCtrl.forward(from: 0);
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child:
          Container(height: 1, color: _gold.withOpacity(0.3)),
        ),
      ),
      body: BlocBuilder<MembershipBloc, MembershipState>(
        builder: (context, state) {
          if (state is MembershipLoading || state is MembershipInitial) {
            return const Center(
              child: CircularProgressIndicator(color: _gold),
            );
          }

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
          final inactive = all
              .where((m) => m.status == MembershipStatus.inactive)
              .length;

          // Duration breakdown
          final sixMonth = all
              .where(
                  (m) => m.duration == MembershipDuration.sixMonths)
              .length;
          final oneYear = all
              .where((m) => m.duration == MembershipDuration.oneYear)
              .length;
          final twoYear = all
              .where((m) => m.duration == MembershipDuration.twoYears)
              .length;

          if (total == 0) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bar_chart_rounded,
                    color: _textSecondary.withOpacity(0.3),
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No data to display',
                    style: TextStyle(
                        color: _textSecondary, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add members to see the chart',
                    style: TextStyle(
                      color: _textSecondary.withOpacity(0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: AnimatedBuilder(
              animation: _barAnim,
              builder: (context, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Status breakdown chart ─────────────────
                    _sectionLabel('Membership Status'),
                    const SizedBox(height: 20),
                    _barChart(
                      bars: [
                        _BarData('Active', active, total, _success),
                        _BarData('Expired', expired, total, _error),
                        _BarData(
                            'Inactive', inactive, total, _textSecondary),
                      ],
                      animation: _barAnim.value,
                    ),
                    const SizedBox(height: 32),

                    // ── Duration breakdown chart ───────────────
                    _sectionLabel('Duration Breakdown'),
                    const SizedBox(height: 20),
                    _barChart(
                      bars: [
                        _BarData('6 Months', sixMonth, total, _gold),
                        _BarData('1 Year', oneYear, total, _goldLight),
                        _BarData(
                            '2 Years', twoYear, total, const Color(0xFFF97316)),
                      ],
                      animation: _barAnim.value,
                    ),
                    const SizedBox(height: 32),

                    // ── Donut-style summary card ───────────────
                    _sectionLabel('Summary'),
                    const SizedBox(height: 16),
                    _summaryGrid(
                        total, active, expired, inactive),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          color: _gold,
          margin: const EdgeInsets.only(right: 8),
        ),
        Text(
          text,
          style: const TextStyle(
            color: _gold,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  Widget _barChart(
      {required List<_BarData> bars, required double animation}) {
    final maxVal =
    bars.map((b) => b.value).reduce((a, b) => a > b ? a : b);
    final safeMax = maxVal == 0 ? 1 : maxVal;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _gold.withOpacity(0.15)),
      ),
      child: Column(
        children: bars.map((bar) {
          final fraction = (bar.value / safeMax) * animation;
          final pct = bars[0].total == 0
              ? 0
              : ((bar.value / bars[0].total) * 100).round();

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      bar.label,
                      style: TextStyle(
                        color: bar.color,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${bar.value}  ($pct%)',
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    // Background track
                    Container(
                      height: 10,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: bar.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    // Animated fill
                    FractionallySizedBox(
                      widthFactor: fraction.clamp(0.0, 1.0),
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              bar.color.withOpacity(0.7),
                              bar.color,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: bar.color.withOpacity(0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _summaryGrid(
      int total, int active, int expired, int inactive) {
    return Row(
      children: [
        _summaryTile('Total', total, _gold,
            Icons.people_outline_rounded),
        const SizedBox(width: 10),
        _summaryTile('Active', active, _success,
            Icons.check_circle_outline_rounded),
        const SizedBox(width: 10),
        _summaryTile(
            'Expired', expired, _error, Icons.timer_off_outlined),
        const SizedBox(width: 10),
        _summaryTile('Inactive', inactive, _textSecondary,
            Icons.block_outlined),
      ],
    );
  }

  Widget _summaryTile(
      String label, int count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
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
              style: const TextStyle(
                  color: _textSecondary, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarData {
  final String label;
  final int value;
  final int total;
  final Color color;
  const _BarData(this.label, this.value, this.total, this.color);
}
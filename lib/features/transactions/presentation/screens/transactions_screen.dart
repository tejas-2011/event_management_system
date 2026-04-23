import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_bloc.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_event.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_state.dart';

// ── Transaction model (in-memory, Phase 8 scope) ──────────────────────────────
enum TransactionType { payment, refund, adjustment }

class TransactionEntity {
  final String id;
  final String membershipNumber;
  final String memberName;
  final double amount;
  final TransactionType type;
  final DateTime date;
  final String notes;

  const TransactionEntity({
    required this.id,
    required this.membershipNumber,
    required this.memberName,
    required this.amount,
    required this.type,
    required this.date,
    required this.notes,
  });

  String get typeLabel {
    switch (type) {
      case TransactionType.payment:
        return 'Payment';
      case TransactionType.refund:
        return 'Refund';
      case TransactionType.adjustment:
        return 'Adjustment';
    }
  }
}

// ── In-memory transaction store (Phase 8 scope) ───────────────────────────────
class _TransactionStore {
  _TransactionStore._();
  static final instance = _TransactionStore._();
  final List<TransactionEntity> _list = [];
  List<TransactionEntity> get all =>
      List.unmodifiable(_list.reversed.toList());
  void add(TransactionEntity t) => _list.add(t);
}

// ── Filter ────────────────────────────────────────────────────────────────────
enum _TxFilter { all, payment, refund, adjustment }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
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
  static const _warning = Color(0xFFF97316);

  _TxFilter _filter = _TxFilter.all;

  List<TransactionEntity> get _filtered {
    final all = _TransactionStore.instance.all;
    if (_filter == _TxFilter.all) return all;
    return all
        .where((t) => t.type.name == _filter.name)
        .toList();
  }

  double get _totalAmount => _TransactionStore.instance.all
      .where((t) => t.type == TransactionType.payment)
      .fold(0, (sum, t) => sum + t.amount);

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/'
          '${d.year}';

  String _formatAmount(double a) =>
      '₹${a.toStringAsFixed(2)}';

  Color _typeColor(TransactionType t) {
    switch (t) {
      case TransactionType.payment:
        return _success;
      case TransactionType.refund:
        return _error;
      case TransactionType.adjustment:
        return _warning;
    }
  }

  IconData _typeIcon(TransactionType t) {
    switch (t) {
      case TransactionType.payment:
        return Icons.arrow_downward_rounded;
      case TransactionType.refund:
        return Icons.arrow_upward_rounded;
      case TransactionType.adjustment:
        return Icons.tune_rounded;
    }
  }

  // ── Add Transaction Sheet ─────────────────────────────────────
  void _openAddSheet(List<MembershipEntity> members) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTransactionSheet(
        members: members,
        onAdd: (tx) {
          _TransactionStore.instance.add(tx);
          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MembershipBloc, MembershipState>(
      builder: (context, state) {
        // Trigger load if not yet loaded
        if (state is MembershipInitial) {
          context.read<MembershipBloc>().add(const LoadMemberships());
        }

        final members = switch (state) {
          MembershipsLoaded s => s.memberships,
          _ => <MembershipEntity>[],
        };

        final filtered = _filtered;

        return Scaffold(
          backgroundColor: _bg,
          appBar: AppBar(
            backgroundColor: _surface,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: const Text(
              'Transactions',
              style: TextStyle(
                color: _textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline_rounded,
                    color: _gold, size: 24),
                onPressed: members.isEmpty ? null : () => _openAddSheet(members),
                tooltip: 'Add Transaction',
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: _gold.withOpacity(0.3)),
            ),
          ),
          body: CustomScrollView(
            slivers: [
              // ── Summary banner ─────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                  child: _summaryBanner(),
                ),
              ),

              // ── Filter chips ───────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: _filterChips(),
                ),
              ),

              // ── Count ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    '${filtered.length} transaction${filtered.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                        color: _textSecondary, fontSize: 12),
                  ),
                ),
              ),

              // ── List or empty ──────────────────────────────────
              filtered.isEmpty
                  ? SliverFillRemaining(child: _emptyState(members))
                  : SliverPadding(
                padding:
                const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (ctx, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _txCard(filtered[i]),
                    ),
                    childCount: filtered.length,
                  ),
                ),
              ),
            ],
          ),
          // FAB — visible when members exist
          floatingActionButton: members.isEmpty
              ? null
              : FloatingActionButton(
            onPressed: () => _openAddSheet(members),
            backgroundColor: _gold,
            foregroundColor: _bg,
            child: const Icon(Icons.add_rounded),
          ),
        );
      },
    );
  }

  // ── Summary Banner ────────────────────────────────────────────
  Widget _summaryBanner() {
    final all = _TransactionStore.instance.all;
    final payments =
        all.where((t) => t.type == TransactionType.payment).length;
    final refunds =
        all.where((t) => t.type == TransactionType.refund).length;
    final adjustments =
        all.where((t) => t.type == TransactionType.adjustment).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _gold.withOpacity(0.25)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined,
                  color: _gold, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Total Payments Collected',
                style:
                TextStyle(color: _textSecondary, fontSize: 12),
              ),
              const Spacer(),
              Text(
                _formatAmount(_totalAmount),
                style: const TextStyle(
                  color: _goldLight,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: _textSecondary.withOpacity(0.12), height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              _miniStat('Payments', payments, _success),
              _miniStat('Refunds', refunds, _error),
              _miniStat('Adjustments', adjustments, _warning),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, int count, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: _textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  // ── Filter Chips ──────────────────────────────────────────────
  Widget _filterChips() {
    final options = [
      (_TxFilter.all, 'All'),
      (_TxFilter.payment, 'Payments'),
      (_TxFilter.refund, 'Refunds'),
      (_TxFilter.adjustment, 'Adjustments'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((o) {
          final isSelected = _filter == o.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _filter = o.$1),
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
                  o.$2,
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

  // ── Transaction Card ──────────────────────────────────────────
  Widget _txCard(TransactionEntity tx) {
    final color = _typeColor(tx.type);
    final icon = _typeIcon(tx.type);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          // Type icon circle
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.12),
              border: Border.all(color: color.withOpacity(0.4)),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.memberName,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  tx.membershipNumber,
                  style: const TextStyle(
                      color: _textSecondary, fontSize: 11),
                ),
                if (tx.notes.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    tx.notes,
                    style: TextStyle(
                      color: _textSecondary.withOpacity(0.7),
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Amount + date
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tx.type == TransactionType.refund
                    ? '- ${_formatAmount(tx.amount)}'
                    : _formatAmount(tx.amount),
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatDate(tx.date),
                style: const TextStyle(
                    color: _textSecondary, fontSize: 11),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  tx.typeLabel,
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Empty State ───────────────────────────────────────────────
  Widget _emptyState(List<MembershipEntity> members) {
    final noMembers = members.isEmpty;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            noMembers
                ? Icons.people_outline_rounded
                : Icons.receipt_long_outlined,
            color: _textSecondary.withOpacity(0.4),
            size: 56,
          ),
          const SizedBox(height: 16),
          Text(
            noMembers
                ? 'No members found'
                : _filter == _TxFilter.all
                ? 'No transactions yet'
                : 'No ${_filter.name}s found',
            style: const TextStyle(
              color: _textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            noMembers
                ? 'Add members first from the Maintenance menu'
                : 'Tap + to record a transaction',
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

// ── Add Transaction Bottom Sheet ──────────────────────────────────────────────
class _AddTransactionSheet extends StatefulWidget {
  final List<MembershipEntity> members;
  final void Function(TransactionEntity) onAdd;

  const _AddTransactionSheet({
    required this.members,
    required this.onAdd,
  });

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  static const _bg = Color(0xFF0D0D1A);
  static const _surface = Color(0xFF1A1040);
  static const _gold = Color(0xFFD4AF37);
  static const _textPrimary = Color(0xFFF0EEF8);
  static const _textSecondary = Color(0xFF9E9BB8);
  static const _inputFill = Color(0xFF12102A);
  static const _error = Color(0xFFFF6B6B);
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  MembershipEntity? _selectedMember;
  TransactionType _selectedType = TransactionType.payment;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedMember == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 400));

    final tx = TransactionEntity(
      id: const Uuid().v4(),
      membershipNumber: _selectedMember!.membershipNumber,
      memberName: _selectedMember!.memberName,
      amount: double.parse(_amountCtrl.text.trim()),
      type: _selectedType,
      date: DateTime.now(),
      notes: _notesCtrl.text.trim(),
    );

    widget.onAdd(tx);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: _textSecondary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title
              const Text(
                'New Transaction',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // ── Member dropdown ──────────────────────────────
              _label('Member'),
              const SizedBox(height: 8),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: _inputFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _textSecondary.withOpacity(0.3)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<MembershipEntity>(
                    value: _selectedMember,
                    isExpanded: true,
                    dropdownColor: _surface,
                    hint: Text(
                      'Select member',
                      style: TextStyle(
                          color: _textSecondary.withOpacity(0.5),
                          fontSize: 14),
                    ),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: _textSecondary),
                    items: widget.members.map((m) {
                      return DropdownMenuItem(
                        value: m,
                        child: Text(
                          '${m.memberName}  ·  ${m.membershipNumber}',
                          style: const TextStyle(
                              color: _textPrimary, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (m) =>
                        setState(() => _selectedMember = m),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Transaction type ─────────────────────────────
              _label('Type'),
              const SizedBox(height: 8),
              _typeSelector(),
              const SizedBox(height: 16),

              // ── Amount ───────────────────────────────────────
              _label('Amount (₹)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true),
                style:
                const TextStyle(color: _textPrimary, fontSize: 15),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Amount is required';
                  }
                  final parsed = double.tryParse(v.trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  hintText: '0.00',
                  hintStyle: TextStyle(
                      color: _textSecondary.withOpacity(0.4),
                      fontSize: 14),
                  prefixIcon: const Icon(
                      Icons.currency_rupee_rounded,
                      color: _textSecondary,
                      size: 18),
                  filled: true,
                  fillColor: _inputFill,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: _textSecondary.withOpacity(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: _textSecondary.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                    const BorderSide(color: _gold, width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                    const BorderSide(color: _error),
                  ),
                  errorStyle:
                  const TextStyle(color: _error, fontSize: 11),
                ),
              ),
              const SizedBox(height: 16),

              // ── Notes ────────────────────────────────────────
              _label('Notes (optional)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                style:
                const TextStyle(color: _textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. Monthly renewal payment',
                  hintStyle: TextStyle(
                      color: _textSecondary.withOpacity(0.4),
                      fontSize: 13),
                  filled: true,
                  fillColor: _inputFill,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: _textSecondary.withOpacity(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                        color: _textSecondary.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                    const BorderSide(color: _gold, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Submit ───────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: _isSubmitting
                        ? null
                        : const LinearGradient(
                      colors: [
                        Color(0xFFD4AF37),
                        Color(0xFFB8960C)
                      ],
                    ),
                    color: _isSubmitting
                        ? _textSecondary.withOpacity(0.3)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: _isSubmitting
                        ? []
                        : [
                      BoxShadow(
                        color: _gold.withOpacity(0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed:
                    (_isSubmitting || _selectedMember == null)
                        ? null
                        : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: _gold, strokeWidth: 2),
                    )
                        : const Text(
                      'RECORD TRANSACTION',
                      style: TextStyle(
                        color: _bg,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          color: _gold,
          margin: const EdgeInsets.only(right: 8),
        ),
        Text(
          text,
          style: const TextStyle(
            color: _gold,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }

  Widget _typeSelector() {
    final options = [
      (TransactionType.payment, 'Payment', Icons.arrow_downward_rounded,
      const Color(0xFF4CAF50)),
      (TransactionType.refund, 'Refund', Icons.arrow_upward_rounded,
      const Color(0xFFFF6B6B)),
      (TransactionType.adjustment, 'Adjustment', Icons.tune_rounded,
      const Color(0xFFF97316)),
    ];

    return Row(
      children: options.map((o) {
        final isSelected = _selectedType == o.$1;
        final color = o.$4;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedType = o.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withOpacity(0.15)
                      : _inputFill,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? color.withOpacity(0.7)
                        : _textSecondary.withOpacity(0.25),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(o.$3,
                        color: isSelected ? color : _textSecondary,
                        size: 18),
                    const SizedBox(height: 4),
                    Text(
                      o.$2,
                      style: TextStyle(
                        color: isSelected ? color : _textSecondary,
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';

import '../bloc/membership_bloc.dart';
import '../bloc/membership_event.dart';
import '../bloc/membership_state.dart';

// Action the user wants to perform
enum _UpdateAction { extend, cancel }

class UpdateMembershipScreen extends StatefulWidget {
  const UpdateMembershipScreen({super.key});

  @override
  State<UpdateMembershipScreen> createState() =>
      _UpdateMembershipScreenState();
}

class _UpdateMembershipScreenState extends State<UpdateMembershipScreen> {
  // ── Theme tokens ──────────────────────────────────────────────
  static const _bg = Color(0xFF0D0D1A);
  static const _surface = Color(0xFF1A1040);
  static const _gold = Color(0xFFD4AF37);
  static const _goldLight = Color(0xFFF0D060);
  static const _textPrimary = Color(0xFFF0EEF8);
  static const _textSecondary = Color(0xFF9E9BB8);
  static const _inputFill = Color(0xFF12102A);
  static const _error = Color(0xFFFF6B6B);
  static const _success = Color(0xFF4CAF50);
  static const _inactive = Color(0xFFFF6B6B);

  // ── Controllers ───────────────────────────────────────────────
  final _searchCtrl = TextEditingController();

  // ── State ─────────────────────────────────────────────────────
  MembershipEntity? _foundMember;
  String? _searchError;
  bool _isSearching = false;
  bool _isSubmitting = false;

  _UpdateAction _selectedAction = _UpdateAction.extend;
  MembershipDuration _selectedDuration = MembershipDuration.sixMonths;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Search ────────────────────────────────────────────────────
  void _searchMember() {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) {
      setState(() => _searchError = 'Please enter a membership number');
      return;
    }

    setState(() {
      _isSearching = true;
      _searchError = null;
      _foundMember = null;
    });

    // Dispatch search event to BLoC
    context.read<MembershipBloc>().add(SearchMembership(query));
  }
  // ── Submit ────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (_foundMember == null) return;
    setState(() => _isSubmitting = true);

    MembershipEntity updated;

    if (_selectedAction == _UpdateAction.extend) {
      final baseDate = _foundMember!.expiryDate.isAfter(DateTime.now())
          ? _foundMember!.expiryDate
          : DateTime.now();
      final newExpiry =
      MembershipEntity.calculateExpiry(baseDate, _selectedDuration);
      updated = _foundMember!.copyWith(
        duration: _selectedDuration,
        expiryDate: newExpiry,
        status: MembershipStatus.active,
      );
    } else {
      updated = _foundMember!.copyWith(status: MembershipStatus.inactive);
    }

    context.read<MembershipBloc>().add(UpdateMembership(updated));
  }
  // ── Success Dialog ────────────────────────────────────────────
  void _showSuccessDialog(MembershipEntity m) {
    final isExtended = _selectedAction == _UpdateAction.extend;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => Dialog(
        backgroundColor: _surface,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon — green for extend, red for cancel
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isExtended ? _success : _inactive,
                    width: 2,
                  ),
                  color: (isExtended ? _success : _inactive)
                      .withOpacity(0.15),
                ),
                child: Icon(
                  isExtended
                      ? Icons.check_rounded
                      : Icons.cancel_outlined,
                  color: isExtended ? _success : _inactive,
                  size: 36,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isExtended
                    ? 'Membership Extended!'
                    : 'Membership Cancelled',
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _dialogInfoRow('Member', m.memberName),
              _dialogInfoRow('Number', m.membershipNumber),
              if (isExtended) ...[
                _dialogInfoRow('Extended By', m.durationLabel),
                _dialogInfoRow('New Expiry', _formatDate(m.expiryDate)),
              ],
              _dialogInfoRow(
                'Status',
                m.status == MembershipStatus.active ? 'Active' : 'Inactive',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogCtx).pop();
                    context.pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: _bg,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dialogInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label: ',
              style:
              const TextStyle(color: _textSecondary, fontSize: 13)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────
  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/'
          '${d.year}';

  String _statusLabel(MembershipStatus s) =>
      s == MembershipStatus.active ? 'Active' : 'Inactive';

  // ── BUILD ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocListener<MembershipBloc, MembershipState>(
        listener: (context, state) {
          if (state is MembershipSearchResult) {
            setState(() {
              _isSearching = false;
              if (state.result == null) {
                _searchError =
                'No membership found for "${_searchCtrl.text.trim()}"';
              } else {
                _foundMember = state.result;
                _selectedAction = _UpdateAction.extend;
                _selectedDuration = MembershipDuration.sixMonths;
              }
            });
          } else if (state is MembershipUpdated) {
            setState(() => _isSubmitting = false);
            _showSuccessDialog(state.membership);
          } else if (state is MembershipError) {
            setState(() {
              _isSearching = false;
              _isSubmitting = false;
              _searchError = state.message;
            });
          }
        },
        child: Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: _gold, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Update Membership',
          style: TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _gold.withOpacity(0.3)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Search Section ─────────────────────────────────
            _sectionLabel('Search Membership'),
            const SizedBox(height: 8),
            _searchBar(),
            if (_searchError != null) ...[
              const SizedBox(height: 8),
              _errorText(_searchError!),
            ],
            const SizedBox(height: 24),

            // ── Member Details (shown after search) ────────────
            if (_foundMember != null) ...[
              _sectionLabel('Member Details'),
              const SizedBox(height: 12),
              _memberDetailsCard(_foundMember!),
              const SizedBox(height: 24),

              // ── Action Selector ────────────────────────────────
              _sectionLabel('Action'),
              const SizedBox(height: 8),
              _actionSelector(),
              const SizedBox(height: 16),

              // ── Duration (only shown for Extend) ──────────────
              if (_selectedAction == _UpdateAction.extend) ...[
                _sectionLabel('Extend By'),
                const SizedBox(height: 8),
                _durationSelector(),
                const SizedBox(height: 12),
                _newExpiryPreview(),
                const SizedBox(height: 16),
              ],

              // ── Cancel warning ─────────────────────────────────
              if (_selectedAction == _UpdateAction.cancel) ...[
                _cancelWarning(),
                const SizedBox(height: 16),
              ],

              // ── Submit Button ──────────────────────────────────
              _submitButton(),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
        )
    );
  }

  // ── Search Bar ────────────────────────────────────────────────
  Widget _searchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: _textPrimary, fontSize: 15),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'Enter membership number e.g. MEM-XXXXXXXX',
              hintStyle: TextStyle(
                  color: _textSecondary.withOpacity(0.5), fontSize: 13),
              prefixIcon:
              const Icon(Icons.badge_outlined, color: _textSecondary, size: 20),
              filled: true,
              fillColor: _inputFill,
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                BorderSide(color: _textSecondary.withOpacity(0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                BorderSide(color: _textSecondary.withOpacity(0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _gold, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _error),
              ),
            ),
            onSubmitted: (_) => _searchMember(),
          ),
        ),
        const SizedBox(width: 10),
        // Search button
        SizedBox(
          height: 52,
          width: 52,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD4AF37), Color(0xFFB8960C)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: _gold.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isSearching ? null : _searchMember,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: _isSearching
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    color: _bg, strokeWidth: 2),
              )
                  : const Icon(Icons.search_rounded, color: _bg, size: 22),
            ),
          ),
        ),
      ],
    );
  }

  // ── Member Details Card ───────────────────────────────────────
  Widget _memberDetailsCard(MembershipEntity m) {
    final isActive = m.status == MembershipStatus.active;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive
              ? _gold.withOpacity(0.4)
              : _inactive.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row — name + status badge
          Row(
            children: [
              Expanded(
                child: Text(
                  m.memberName,
                  style: const TextStyle(
                    color: _textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isActive ? _success : _inactive).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (isActive ? _success : _inactive).withOpacity(0.5),
                  ),
                ),
                child: Text(
                  _statusLabel(m.status),
                  style: TextStyle(
                    color: isActive ? _success : _inactive,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: _textSecondary.withOpacity(0.15), height: 1),
          const SizedBox(height: 12),
          _detailRow(Icons.badge_outlined, 'Number', m.membershipNumber),
          const SizedBox(height: 8),
          _detailRow(Icons.email_outlined, 'Email', m.email),
          const SizedBox(height: 8),
          _detailRow(Icons.phone_outlined, 'Phone', m.phone),
          const SizedBox(height: 8),
          _detailRow(
              Icons.calendar_today_outlined, 'Start Date', _formatDate(m.startDate)),
          const SizedBox(height: 8),
          _detailRow(
            Icons.event_busy_outlined,
            'Expiry Date',
            _formatDate(m.expiryDate),
            valueColor: m.expiryDate.isBefore(DateTime.now())
                ? _inactive
                : _goldLight,
          ),
          const SizedBox(height: 8),
          _detailRow(Icons.timer_outlined, 'Duration', m.durationLabel),
        ],
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String value, {
        Color? valueColor,
      }) {
    return Row(
      children: [
        Icon(icon, color: _textSecondary, size: 16),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(color: _textSecondary, fontSize: 13),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: valueColor ?? _textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ── Action Selector ───────────────────────────────────────────
  Widget _actionSelector() {
    final options = [
      (_UpdateAction.extend, 'Extend Membership', Icons.update_rounded),
      (_UpdateAction.cancel, 'Cancel Membership', Icons.cancel_outlined),
    ];

    return Container(
      decoration: BoxDecoration(
        color: _inputFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _textSecondary.withOpacity(0.3)),
      ),
      child: Column(
        children: options.map((option) {
          final isSelected = _selectedAction == option.$1;
          final isLast = option.$1 == _UpdateAction.cancel;
          final isCancel = option.$1 == _UpdateAction.cancel;

          return Column(
            children: [
              InkWell(
                onTap: () =>
                    setState(() => _selectedAction = option.$1),
                borderRadius: isLast
                    ? const BorderRadius.vertical(
                    bottom: Radius.circular(12))
                    : BorderRadius.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  child: Row(
                    children: [
                      Radio<_UpdateAction>(
                        value: option.$1,
                        groupValue: _selectedAction,
                        onChanged: (val) =>
                            setState(() => _selectedAction = val!),
                        activeColor: isCancel ? _inactive : _gold,
                        materialTapTargetSize:
                        MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        option.$3,
                        color: isSelected
                            ? (isCancel ? _inactive : _goldLight)
                            : _textSecondary,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          option.$2,
                          style: TextStyle(
                            color: isSelected
                                ? (isCancel ? _inactive : _goldLight)
                                : _textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: (isCancel ? _inactive : _gold)
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'SELECTED',
                            style: TextStyle(
                              color: isCancel ? _inactive : _gold,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  color: _textSecondary.withOpacity(0.15),
                  indent: 12,
                  endIndent: 12,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ── Duration Selector ─────────────────────────────────────────
  Widget _durationSelector() {
    final options = [
      (MembershipDuration.sixMonths, '6 Months'),
      (MembershipDuration.oneYear, '1 Year'),
      (MembershipDuration.twoYears, '2 Years'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: _inputFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _textSecondary.withOpacity(0.3)),
      ),
      child: Column(
        children: options.map((option) {
          final isSelected = _selectedDuration == option.$1;
          final isLast = option.$1 == MembershipDuration.twoYears;

          return Column(
            children: [
              InkWell(
                onTap: () =>
                    setState(() => _selectedDuration = option.$1),
                borderRadius: isLast
                    ? const BorderRadius.vertical(
                    bottom: Radius.circular(12))
                    : BorderRadius.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  child: Row(
                    children: [
                      Radio<MembershipDuration>(
                        value: option.$1,
                        groupValue: _selectedDuration,
                        onChanged: (val) =>
                            setState(() => _selectedDuration = val!),
                        activeColor: _gold,
                        materialTapTargetSize:
                        MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          option.$2,
                          style: TextStyle(
                            color: isSelected ? _goldLight : _textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _gold.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'SELECTED',
                            style: TextStyle(
                              color: _gold,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  color: _textSecondary.withOpacity(0.15),
                  indent: 12,
                  endIndent: 12,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ── New Expiry Preview ────────────────────────────────────────
  Widget _newExpiryPreview() {
    final baseDate = _foundMember!.expiryDate.isAfter(DateTime.now())
        ? _foundMember!.expiryDate
        : DateTime.now();
    final newExpiry =
    MembershipEntity.calculateExpiry(baseDate, _selectedDuration);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _gold.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _gold.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: _gold, size: 16),
          const SizedBox(width: 10),
          const Text(
            'New expiry will be  ',
            style: TextStyle(color: _textSecondary, fontSize: 12),
          ),
          Text(
            _formatDate(newExpiry),
            style: const TextStyle(
              color: _goldLight,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ── Cancel Warning ────────────────────────────────────────────
  Widget _cancelWarning() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _inactive.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _inactive.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded,
              color: _inactive, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'This will mark the membership as Inactive. This action can be reversed by extending the membership.',
              style: TextStyle(color: _inactive, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // ── Error Text ────────────────────────────────────────────────
  Widget _errorText(String message) {
    return Row(
      children: [
        const Icon(Icons.error_outline_rounded, color: _error, size: 14),
        const SizedBox(width: 6),
        Text(
          message,
          style: const TextStyle(color: _error, fontSize: 12),
        ),
      ],
    );
  }

  // ── Section Label ─────────────────────────────────────────────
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

  // ── Submit Button ─────────────────────────────────────────────
  Widget _submitButton() {
    final isCancel = _selectedAction == _UpdateAction.cancel;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _isSubmitting
              ? null
              : LinearGradient(
            colors: isCancel
                ? [
              const Color(0xFFFF6B6B),
              const Color(0xFFCC4444),
            ]
                : [
              const Color(0xFFD4AF37),
              const Color(0xFFB8960C),
            ],
          ),
          color: _isSubmitting ? _textSecondary.withOpacity(0.3) : null,
          borderRadius: BorderRadius.circular(14),
          boxShadow: _isSubmitting
              ? []
              : [
            BoxShadow(
              color: (isCancel ? _inactive : _gold).withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: _isSubmitting
              ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              color: isCancel ? _inactive : _gold,
              strokeWidth: 2,
            ),
          )
              : Text(
            isCancel ? 'CANCEL MEMBERSHIP' : 'EXTEND MEMBERSHIP',
            style: const TextStyle(
              color: _bg,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
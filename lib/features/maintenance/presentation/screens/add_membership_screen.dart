import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_bloc.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_event.dart';
import 'package:event_management_system/features/maintenance/presentation/bloc/membership_state.dart';

class AddMembershipScreen extends StatefulWidget {
  const AddMembershipScreen({super.key});

  @override
  State<AddMembershipScreen> createState() => _AddMembershipScreenState();
}

class _AddMembershipScreenState extends State<AddMembershipScreen> {
  // ── Theme tokens ──────────────────────────────────────────────
  static const _bg = Color(0xFF0D0D1A);
  static const _surface = Color(0xFF1A1040);
  static const _gold = Color(0xFFD4AF37);
  static const _goldLight = Color(0xFFF0D060);
  static const _textPrimary = Color(0xFFF0EEF8);
  static const _textSecondary = Color(0xFF9E9BB8);
  static const _inputFill = Color(0xFF12102A);
  static const _error = Color(0xFFFF6B6B);

  // ── Form ──────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  DateTime? _selectedDob;
  MembershipDuration _selectedDuration = MembershipDuration.sixMonths;
  bool _isSubmitting = false;
  bool _termsAccepted = false;

  // Auto-generated once when screen is created
  final String _membershipNumber =
      'MEM-${const Uuid().v4().substring(0, 8).toUpperCase()}';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  // ── Submit ────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (_selectedDob == null) {
      _showError('Please select Date of Birth.');
      return;
    }
    if (!_termsAccepted) {
      _showError('Please accept the terms & conditions to proceed.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final now = DateTime.now();
    final expiry = MembershipEntity.calculateExpiry(now, _selectedDuration);

    final membership = MembershipEntity(
      membershipNumber: _membershipNumber,
      memberName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      dateOfBirth: _selectedDob!,
      duration: _selectedDuration,
      startDate: now,
      expiryDate: expiry,
      status: MembershipStatus.active,
    );

    context.read<MembershipBloc>().add(AddMembership(membership));
  }

  // ── Error Snackbar ────────────────────────────────────────────
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: _error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Success Dialog ────────────────────────────────────────────
  void _showSuccessDialog(MembershipEntity m) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => Dialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _gold, width: 2),
                  color: _gold.withOpacity(0.15),
                ),
                child: const Icon(Icons.check_rounded, color: _gold, size: 36),
              ),
              const SizedBox(height: 20),
              const Text(
                'Membership Added!',
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _dialogInfoRow('Member', m.memberName),
              _dialogInfoRow('Number', m.membershipNumber),
              _dialogInfoRow('Duration', m.durationLabel),
              _dialogInfoRow('Expires', _formatDate(m.expiryDate)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(dialogCtx).pop();
                        _resetForm();
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: _gold),
                        foregroundColor: _gold,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Add Another'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(dialogCtx).pop();
                        context.pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: _bg,
                        padding: const EdgeInsets.symmetric(vertical: 12),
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
              style: const TextStyle(color: _textSecondary, fontSize: 13)),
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

  // ── Reset Form ────────────────────────────────────────────────
  void _resetForm() {
    _formKey.currentState?.reset();
    _nameCtrl.clear();
    _emailCtrl.clear();
    _phoneCtrl.clear();
    _addressCtrl.clear();
    setState(() {
      _selectedDob = null;
      _selectedDuration = MembershipDuration.sixMonths;
      _termsAccepted = false;
    });
  }

  // ── Date Formatter ────────────────────────────────────────────
  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/'
          '${d.year}';

  // ── BUILD ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocListener<MembershipBloc, MembershipState>(
      listener: (context, state) {
        if (state is MembershipAdded) {
          setState(() => _isSubmitting = false);
          _showSuccessDialog(state.membership);
        } else if (state is MembershipError) {
          setState(() => _isSubmitting = false);
          _showError(state.message);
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
            'Add Membership',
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Membership Number ────────────────────────────
                _sectionLabel('Membership Number'),
                const SizedBox(height: 8),
                _membershipNumberBadge(),
                const SizedBox(height: 24),

                // ── Personal Details ─────────────────────────────
                _sectionLabel('Personal Details'),
                const SizedBox(height: 12),

                _buildTextField(
                  controller: _nameCtrl,
                  label: 'Member Name',
                  hint: 'Enter full name',
                  icon: Icons.person_outline_rounded,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Member name is required';
                    }
                    if (v.trim().length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _emailCtrl,
                  label: 'Email Address',
                  hint: 'Enter email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Email is required';
                    }
                    final emailRegex =
                    RegExp(r'^\w[\w.\-]*@(\w[\w\-]*\.)+\w{2,4}$');
                    if (!emailRegex.hasMatch(v.trim())) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _phoneCtrl,
                  label: 'Phone Number',
                  hint: 'Enter phone number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Phone number is required';
                    }
                    if (v.trim().length < 7) {
                      return 'Enter a valid phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                _buildTextField(
                  controller: _addressCtrl,
                  label: 'Address',
                  hint: 'Enter full address',
                  icon: Icons.location_on_outlined,
                  maxLines: 3,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Address is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Date of Birth ────────────────────────────────
                _sectionLabel('Date of Birth'),
                const SizedBox(height: 8),
                _dobPicker(),
                const SizedBox(height: 24),

                // ── Membership Duration ──────────────────────────
                _sectionLabel('Membership Duration'),
                const SizedBox(height: 8),
                _durationSelector(),
                const SizedBox(height: 12),
                _expiryPreview(),
                const SizedBox(height: 32),

// ── Terms Checkbox ─────────────────────────────────────────────
                _sectionLabel('Confirmation'),
                const SizedBox(height: 10),
                _termsCheckbox(),
                const SizedBox(height: 20),

// ── Submit ─────────────────────────────────────────────────────
                _submitButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Widgets ───────────────────────────────────────────────────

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

  Widget _membershipNumberBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _gold.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _gold.withOpacity(0.5), width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.badge_outlined, color: _gold, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _membershipNumber,
              style: const TextStyle(
                color: _goldLight,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'AUTO',
              style: TextStyle(
                color: _gold,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: _textPrimary, fontSize: 15),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: _textSecondary, fontSize: 13),
        hintStyle:
        TextStyle(color: _textSecondary.withOpacity(0.5), fontSize: 13),
        prefixIcon: Icon(icon, color: _textSecondary, size: 20),
        filled: true,
        fillColor: _inputFill,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _textSecondary.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _textSecondary.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _gold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _error, width: 1.5),
        ),
        errorStyle: const TextStyle(color: _error, fontSize: 11),
      ),
    );
  }

  Widget _dobPicker() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: DateTime(now.year - 25, now.month, now.day),
            firstDate: DateTime(1900),
            lastDate: now,
            builder: (ctx, child) => Theme(
              data: ThemeData.dark().copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: _gold,
                  onPrimary: _bg,
                  surface: _surface,
                  onSurface: _textPrimary,
                ),
                dialogBackgroundColor: _surface,
              ),
              child: child!,
            ),
          );
          if (picked != null && mounted) {
            setState(() => _selectedDob = picked);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _inputFill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _selectedDob == null
                  ? _textSecondary.withOpacity(0.3)
                  : _gold.withOpacity(0.6),
              width: _selectedDob == null ? 1 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: _selectedDob == null ? _textSecondary : _gold,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                _selectedDob == null
                    ? 'Select date of birth'
                    : _formatDate(_selectedDob!),
                style: TextStyle(
                  color: _selectedDob == null
                      ? _textSecondary.withOpacity(0.5)
                      : _textPrimary,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.chevron_right_rounded,
                color: _selectedDob == null ? _textSecondary : _gold,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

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
                onTap: () => setState(() => _selectedDuration = option.$1),
                borderRadius: isLast
                    ? const BorderRadius.vertical(bottom: Radius.circular(12))
                    : BorderRadius.zero,
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    children: [
                      Radio<MembershipDuration>(
                        value: option.$1,
                        groupValue: _selectedDuration,
                        onChanged: (val) =>
                            setState(() => _selectedDuration = val!),
                        activeColor: _gold,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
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

  Widget _expiryPreview() {
    final now = DateTime.now();
    final expiry = MembershipEntity.calculateExpiry(now, _selectedDuration);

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
            'Membership will expire on  ',
            style: TextStyle(color: _textSecondary, fontSize: 12),
          ),
          Text(
            _formatDate(expiry),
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

  Widget _termsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: _termsAccepted,
            onChanged: (val) => setState(() => _termsAccepted = val ?? false),
            activeColor: _gold,
            checkColor: _bg,
            side: BorderSide(
              color: _termsAccepted ? _gold : _textSecondary.withOpacity(0.5),
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _termsAccepted = !_termsAccepted),
            child: RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 13, color: _textSecondary),
                children: [
                  TextSpan(text: 'I confirm that all information provided is accurate and I agree to the '),
                  TextSpan(
                    text: 'membership terms & conditions',
                    style: TextStyle(
                      color: _gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: '.  (checked = yes, unchecked = no)'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
  Widget _submitButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _isSubmitting
              ? null
              : const LinearGradient(
            colors: [Color(0xFFD4AF37), Color(0xFFB8960C)],
          ),
          color: _isSubmitting ? _textSecondary.withOpacity(0.3) : null,
          borderRadius: BorderRadius.circular(14),
          boxShadow: _isSubmitting
              ? []
              : [
            BoxShadow(
              color: _gold.withOpacity(0.4),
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
              ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                color: _gold, strokeWidth: 2),
          )
              : const Text(
            'ADD MEMBERSHIP',
            style: TextStyle(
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
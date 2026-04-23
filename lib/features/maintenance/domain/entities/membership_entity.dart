import 'package:equatable/equatable.dart';

enum MembershipDuration { sixMonths, oneYear, twoYears }

enum MembershipStatus { active, inactive }

class MembershipEntity extends Equatable {
  final String membershipNumber;
  final String memberName;
  final String email;
  final String phone;
  final String address;
  final DateTime dateOfBirth;
  final MembershipDuration duration;
  final DateTime startDate;
  final DateTime expiryDate;
  final MembershipStatus status;

  const MembershipEntity({
    required this.membershipNumber,
    required this.memberName,
    required this.email,
    required this.phone,
    required this.address,
    required this.dateOfBirth,
    required this.duration,
    required this.startDate,
    required this.expiryDate,
    required this.status,
  });

  /// Returns human-readable label for duration
  String get durationLabel {
    switch (duration) {
      case MembershipDuration.sixMonths:
        return '6 Months';
      case MembershipDuration.oneYear:
        return '1 Year';
      case MembershipDuration.twoYears:
        return '2 Years';
    }
  }

  /// Calculate expiry date based on start date + duration
  static DateTime calculateExpiry(DateTime start, MembershipDuration duration) {
    switch (duration) {
      case MembershipDuration.sixMonths:
        return DateTime(start.year, start.month + 6, start.day);
      case MembershipDuration.oneYear:
        return DateTime(start.year + 1, start.month, start.day);
      case MembershipDuration.twoYears:
        return DateTime(start.year + 2, start.month, start.day);
    }
  }

  MembershipEntity copyWith({
    String? membershipNumber,
    String? memberName,
    String? email,
    String? phone,
    String? address,
    DateTime? dateOfBirth,
    MembershipDuration? duration,
    DateTime? startDate,
    DateTime? expiryDate,
    MembershipStatus? status,
  }) {
    return MembershipEntity(
      membershipNumber: membershipNumber ?? this.membershipNumber,
      memberName: memberName ?? this.memberName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      duration: duration ?? this.duration,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
    membershipNumber,
    memberName,
    email,
    phone,
    address,
    dateOfBirth,
    duration,
    startDate,
    expiryDate,
    status,
  ];
}